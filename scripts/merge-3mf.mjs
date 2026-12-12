#!/usr/bin/env node
// Combine OpenSCAD 3MF exports into one 3MF: a single object made of one named,
// colored part per input. The inputs must share their origin.
// Usage: merge-3mf.mjs <out.3mf> <label>=<part.3mf> ...
import { readFileSync, writeFileSync } from "node:fs";
import { crc32, deflateRawSync, inflateRawSync } from "node:zlib";

const MODEL = "3D/3dmodel.model";

// Reads one entry through its local header. OpenSCAD writes zip64 archives;
// inflate stops at the end of the stream, so the sizes are not needed.
function readEntry(file, name) {
  const zip = readFileSync(file);
  for (let at = zip.indexOf(name); at >= 0; at = zip.indexOf(name, at + 1)) {
    const head = at - 30;
    if (head < 0 || zip.readUInt32LE(head) !== 0x04034b50) continue;
    const data = zip.subarray(at + name.length + zip.readUInt16LE(head + 28));
    const method = zip.readUInt16LE(head + 8);
    if (method !== 8) throw new Error(`${file}: unsupported compression ${method}`);
    return inflateRawSync(data).toString("utf8");
  }
  throw new Error(`${file}: no ${name}`);
}

const attribute = (tag, name) => tag.match(new RegExp(`\\s${name}="([^"]*)"`))?.[1];
const escape = (s) => s.replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);

// The meshes of one export, without their material references, and the color
// of its first triangle (or of its object).
function readPart(file) {
  const xml = readEntry(file, MODEL);
  const colors = new Map();
  for (const [, tag, body] of xml.matchAll(/<basematerials\b([^>]*)>([\s\S]*?)<\/basematerials>/g))
    colors.set(attribute(tag, "id"), [...body.matchAll(/<base\b[^>]*>/g)]
      .map(([base]) => attribute(base, "displaycolor")));
  let color;
  const meshes = [];
  for (const [, tag, mesh] of xml.matchAll(/<object\b([^>]*)>\s*(<mesh>[\s\S]*?<\/mesh>)/g)) {
    const first = mesh.match(/<triangle\b[^>]*>/)?.[0] ?? "";
    const group = attribute(first, "pid") ?? attribute(tag, "pid");
    const index = attribute(first, "p1") ?? attribute(tag, "pindex");
    color ??= colors.get(group)?.[Number(index)];
    meshes.push(mesh.replace(/\s(pid|p1|p2|p3)="[^"]*"/g, ""));
  }
  if (!meshes.length) throw new Error(`${file}: no mesh`);
  return { meshes, color };
}

function writeZip(file, entries) {
  const local = [];
  const central = [];
  let offset = 0;
  for (const [name, text] of entries) {
    const data = Buffer.from(text);
    const packed = deflateRawSync(data, { level: 9 });
    const header = Buffer.alloc(30);
    header.writeUInt32LE(0x04034b50, 0);
    header.writeUInt16LE(20, 4);
    header.writeUInt16LE(8, 8);
    header.writeUInt16LE(0x21, 12); // 1980-01-01, so equal input gives equal output
    header.writeUInt32LE(crc32(data), 14);
    header.writeUInt32LE(packed.length, 18);
    header.writeUInt32LE(data.length, 22);
    header.writeUInt16LE(name.length, 26);
    const record = Buffer.alloc(46);
    record.writeUInt32LE(0x02014b50, 0);
    record.writeUInt16LE(20, 4);
    header.copy(record, 6, 4, 30);
    record.writeUInt32LE(offset, 42);
    local.push(header, Buffer.from(name), packed);
    central.push(record, Buffer.from(name));
    offset += header.length + name.length + packed.length;
  }
  const directory = Buffer.concat(central);
  const end = Buffer.alloc(22);
  end.writeUInt32LE(0x06054b50, 0);
  end.writeUInt16LE(entries.length, 8);
  end.writeUInt16LE(entries.length, 10);
  end.writeUInt32LE(directory.length, 12);
  end.writeUInt32LE(offset, 16);
  writeFileSync(file, Buffer.concat([...local, directory, end]));
}

const [out, ...inputs] = process.argv.slice(2);
if (!out || !inputs.length) {
  console.error("usage: merge-3mf.mjs <out.3mf> <label>=<part.3mf> ...");
  process.exit(2);
}

const parts = inputs.map((input) => {
  const split = input.indexOf("=");
  return { label: input.slice(0, split), ...readPart(input.slice(split + 1)) };
});

// Fully opaque: OpenSCAD can write an alpha of 00.
const materials = parts.map((p) =>
  `   <base name="${escape(p.label)}" displaycolor="${(p.color ?? "#B0B0B0").slice(0, 7)}FF"/>`);
const objects = [];
let id = 1;
parts.forEach((part, material) => {
  for (const mesh of part.meshes)
    objects.push({ id: ++id, xml:
      `  <object id="${id}" name="${escape(part.label)}" type="model" pid="1" pindex="${material}">\n${mesh}\n  </object>` });
});
const whole = ++id;

const model = `<?xml version="1.0" encoding="utf-8"?>
<model xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" unit="millimeter" xml:lang="en-US">
 <resources>
  <basematerials id="1">
${materials.join("\n")}
  </basematerials>
${objects.map((o) => o.xml).join("\n")}
  <object id="${whole}" name="${escape(out.split("/").pop().replace(/\.3mf$/, ""))}" type="model">
   <components>
${objects.map((o) => `    <component objectid="${o.id}"/>`).join("\n")}
   </components>
  </object>
 </resources>
 <build>
  <item objectid="${whole}"/>
 </build>
</model>
`;

writeZip(out, [
  ["[Content_Types].xml", `<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>
`],
  ["_rels/.rels", `<?xml version="1.0" encoding="utf-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel" Target="/3D/3dmodel.model"/>
</Relationships>
`],
  [MODEL, model],
]);

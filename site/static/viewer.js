import * as THREE from "three";
import { STLLoader } from "three/addons/loaders/STLLoader.js";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";

document.querySelectorAll(".viewer").forEach((el) => {
  const base = el.dataset.base;
  const buttons = el.closest(".model").querySelectorAll(".variants button");
  el.innerHTML = "";

  const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
  renderer.setPixelRatio(window.devicePixelRatio);
  el.appendChild(renderer.domElement);

  const scene = new THREE.Scene();
  scene.add(new THREE.HemisphereLight(0xffffff, 0x445566, 1.1));
  const key = new THREE.DirectionalLight(0xffffff, 1.6);
  key.position.set(1, -1, 2);
  scene.add(key);

  const camera = new THREE.PerspectiveCamera(35, 1, 0.1, 2000);
  camera.up.set(0, 0, 1); // OpenSCAD is Z-up
  const controls = new OrbitControls(camera, renderer.domElement);
  controls.enableDamping = true;
  controls.autoRotate = true;
  controls.autoRotateSpeed = 1.5;
  controls.addEventListener("start", () => (controls.autoRotate = false));

  const loader = new STLLoader();
  let mesh = null;

  function load(file) {
    loader.load(base + file, (geo) => {
      geo.computeVertexNormals();
      geo.center();
      if (mesh) { scene.remove(mesh); mesh.geometry.dispose(); }
      mesh = new THREE.Mesh(
        geo,
        new THREE.MeshStandardMaterial({ color: 0x3f72b0, roughness: 0.55, metalness: 0.05 })
      );
      scene.add(mesh);
      geo.computeBoundingSphere();
      const r = geo.boundingSphere.radius;
      const dist = r / Math.sin((camera.fov * Math.PI) / 360) * 1.1;
      camera.position.set(dist * 0.6, -dist * 0.7, dist * 0.5);
      camera.far = dist * 10;
      camera.updateProjectionMatrix();
      controls.target.set(0, 0, 0);
      controls.update();
    });
  }

  buttons.forEach((b) =>
    b.addEventListener("click", () => {
      buttons.forEach((x) => x.classList.toggle("active", x === b));
      load(b.dataset.stl);
    })
  );

  function resize() {
    const w = el.clientWidth, h = el.clientHeight;
    renderer.setSize(w, h, false);
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
  }
  new ResizeObserver(resize).observe(el);
  resize();

  renderer.setAnimationLoop(() => {
    controls.update();
    renderer.render(scene, camera);
  });

  load(el.dataset.initial);
});

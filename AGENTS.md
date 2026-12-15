# Repository instructions

## OpenSCAD indentation

Use **brace-based indentation** in OpenSCAD files. Put each step of an unbraced chain on its own line at the same indentation level. This applies to control statements such as `for` and to module calls that take a child, such as `rotate()` and `translate()`.

Indent the contents of each brace block by four spaces. Align the closing brace with the statement that opens the block. The same rules apply to chains inside a block.

```scad
module side_tabs() {
    for (deg = [0, 180])
    rotate(deg)
    hull() {
        translate([0, 16, 4])
        rotate([0, 90])
        cylinder(h = 3, d = 3, center = true);

        translate([-1.5, 14.5, 0])
        cube([3, 1, 12]);
    }
}
```

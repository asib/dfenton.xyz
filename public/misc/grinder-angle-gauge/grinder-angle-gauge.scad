// Angle gauge for a grinder tool rest
// A 3D-printed stand-in tool that sets a grinder's flat tool rest to a bevel
// angle. The gauge sets itself from the real tool, so nothing is measured or
// worked out at the grinder.
//
// The block's nose seats on the stopped wheel on two pads. The foot is a
// separate sole that slides on a steep ramp under the block's tail. Behind the
// tail is a slot between the block and an upright on the sole.
//
// To set the gauge, stand it on a flat surface, loosen the lock, lay the tool
// in the slot with its tip against the side plate, press the block down and
// tighten the lock. Pressing down drives the sole forward until the slot closes
// on the tool. Each millimetre the slot opens lowers the foot by very nearly
// what the bevel angle needs for a tool that much thicker.
//
// Then seat the block's nose on the stopped wheel with the side plate's lip
// against the wheel's flat side, bring the rest up under the foot, and lock the
// rest. A tool laid on the rest now grinds at the bevel angle.
//
// There is one block for each bevel angle and one sole that fits them all. The
// sole depends only on the Sole, Lock and Block_width settings and on the side
// plate's thickness and side.
//
// All dimensions are millimetres. Each single-part view shows the part as it
// prints: the block and the sole standing on end, the knob upside down. None
// needs supports. Never use the gauge with the wheel turning.

/* [View] */
// Assembly shows the gauge on a wheel and a tool rest, with a tool in its slot. The other views are the parts to print.
View = "assembly"; // [assembly:Assembly on the wheel, block:Block only (print one per angle), sole:Sole only (print one), knob:Knob only (print one)]
// Separation of the gauge's parts, in percent. Zero is assembled.
Explode = 0; // [0:1:100]
// Thickness of the tool in the slot, in the assembly.
Tool_thickness = 4; // [1:0.5:14]

/* [Grind] */
// Bevel angle in degrees, measured heel to edge across the hollow grind.
Bevel_angle = 25; // [15:0.5:45]
// Thinnest tool the slot closes on.
Thickness_min = 2; // [1:0.5:6]
// Thickest tool the slot opens to. A wider range is slightly less exact; the build notes say by how much.
Thickness_max = 8; // [3:0.5:11]

/* [Wheel] */
// Diameter of your wheel. Measure it; a worn wheel is smaller than its label says.
Wheel_diameter = 203.2; // [150:0.1:260]
// Width of the wheel, for the reference model only.
Wheel_width = 25.4; // [10:0.1:50]

/* [Block] */
// Width of the block and the sole across the rest.
Block_width = 70; // [40:1:110]
// How far the nose reaches past the top of the wheel, in degrees.
Nose_past_crest = 10; // [2:1:25]
// Least thickness of the block above the wheel.
Roof = 6; // [4:0.5:12]
// Engrave the bevel angle, tool range and wheel size on the block's top.
Label = true;

/* [Side plate] */
// Side of the wheel the side plate sits on, as you stand at the grinder. A right-hand block needs a right-hand sole.
Plate_side = "right"; // [left:Left, right:Right]
// Thickness of the side plate.
Plate_thickness = 4; // [3:0.5:8]
// A lip on the side plate bears on the wheel's flat side and squares the gauge to the wheel.
Lip = true;
// How far the lip reaches down the side of the wheel.
Lip_depth = 6; // [2:0.5:12]

/* [Sole] */
// Pitch of the ramp the sole slides on, in degrees. Blocks share a sole only if they share this. 33.8 is the best single value for 25 and 30 degree bevels on an 8 inch wheel.
Ramp_angle = 33.8; // [28:0.1:40]

/* [Lock] */
// Hex bolt that clamps the sole to the side plate.
Bolt = "M6"; // [M6:M6, quarter:1/4-20]
// Length of that bolt under its head. A shorter bolt sits with its head sunk deeper into the sole.
Bolt_length = 70; // [50:1:120]
// Room round the bolt for the knob or a wing nut to turn, as a radius.
Knob_swing = 15; // [10:0.5:25]

/* [Knob] */
// Width across the flats of the nut pressed into the knob. Measure yours; many M6 nuts are under the standard 10 mm.
Nut_flats = 9.83; // [8:0.01:12]
// Thickness of that nut.
Nut_thickness = 4.86; // [3:0.01:8]
// Added to the nut width for the knob's pocket, so the nut presses in.
Nut_clearance = 0.15; // [0:0.05:0.5]
// Diameter across the knob's lobes.
Knob_diameter = 29; // [24:1:50]
// Height of the knob.
Knob_height = 16; // [10:1:30]
// Number of lobes.
Knob_lobes = 6; // [3:1:7]

/* [Hidden] */

// The site's drawing pass draws every facet of a curve, so it uses fewer.
drawing = !is_undef($misc_drawing) && $misc_drawing;
$fn = drawing ? 24 : 48;
hardware_fn = drawing ? 8 : 24;
knob_steps = drawing ? 2 : 6;  // along each arc of the knob's outline

step_h = 3;          // height of the heel's underside above the rest
pad_deg = 4;         // arc of each pad
pad_relief = 0.3;    // how far the saddle stands off the wheel between the pads
corner_relief = 0.8; // clearance for the wheel's corner where the saddle meets the lip
label_depth = 0.6;
arc_step = 0.5;      // degrees per facet on the arcs round the wheel

sole_ramp = 20;      // length of the sole's ramp, from its front to its jaw
sole_min = 3;        // least thickness of the sole, under the slot
tail_min = 5;        // least thickness of the block over the ramp
upright_w = 16;      // thickness of the sole's upright
margin = 0.5;        // travel beyond each end of the thickness range
foot_end = -3;       // the heel stops this far short of where the wheel meets the rest
sole_gap = 2;        // the sole stops this far short of the heel, at the thinnest setting
washer_r = 10;       // seat for the washer on the side plate
corner = 1.5;        // chamfer on the top corner of each jaw, where a print seam may land

bolt_d = Bolt == "M6" ? 6 : 6.35;
head_flats = Bolt == "M6" ? 10 : 11.11;
head_h = 4;
hole = bolt_d + 0.5;
pocket_flats = head_flats + 0.4;
washer_t = 1.6;
wing_nut_h = 6;      // thread a wing nut needs
bolt_spare = 2;      // bolt left showing beyond a wing nut

// The gauge is worked out in the plane of its side view: x runs along the rest
// toward the wheel, y is height above the rest, and the block and the sole are
// extruded along z from the side plate's outer face.

mirrored = Plate_side == "right";
R = Wheel_diameter / 2;

// The bolt's head sits in a hex pocket in the sole's far face, as deep as it
// takes for the bolt to reach through the side plate, a washer and a wing nut.
pocket_h = max(head_h + 0.4, Block_width + Plate_thickness + washer_t + wing_nut_h + bolt_spare - Bolt_length);
// Bolt standing out of the side plate.
bolt_out = Bolt_length - (Block_width - pocket_h + Plate_thickness);

// The knob's nut pocket is a whole number of 0.2 mm layers deep and a little
// shallower than the nut, so the nut and not the plastic bears on the washer.
nut_pocket = floor((Nut_thickness - 0.5) / 0.2 + 0.001) * 0.2;
nut_proud = Nut_thickness - nut_pocket;
knob_pocket_flats = Nut_flats + Nut_clearance;

// --- The sole, from the front corner of its foot ---

drop = sin(Ramp_angle);                       // the foot falls this much per mm the slot opens
uf = [cos(Ramp_angle), sin(Ramp_angle)];      // along the ramp, toward the wheel and up
nv = [-sin(Ramp_angle), cos(Ramp_angle)];     // square to the ramp, up and back

sF = [0, sole_min + sole_ramp * drop];        // top front corner
sU = sF - sole_ramp * uf;                     // foot of the sole's jaw
bolt_y = Knob_swing + 1;
sole_top = bolt_y + pocket_flats / cos(30) / 2 + 2;
function on_jaw(y) = sU + ((y - sU[1]) / cos(Ramp_angle)) * nv;
function on_back(y) = let(b = sU - upright_w * uf) b + ((y - b[1]) / cos(Ramp_angle)) * nv;
sC = let(m = sU - upright_w / 2 * uf) m + ((bolt_y - m[1]) / cos(Ramp_angle)) * nv;  // the bolt's axis

// Foot, front, ramp, a small relief in the corner of the slot, and the upright.
sole_pts = [on_back(0), [0, 0], sF, sU + 1.2 * uf, sU - 0.6 * nv,
    on_jaw(sole_top) - corner * nv, on_jaw(sole_top) - [corner, 0], on_back(sole_top)];

// --- The block ---

// Half the angle the hollow-ground bevel takes up at the wheel's axis. The
// bevel's heel and edge lie this far either side of the bevel angle, so the
// chord between them is at exactly the bevel angle.
function half_hollow(t) = asin(t / (2 * R * sin(Bevel_angle)));
// From the wheel's axis up to the rest's surface, for a tool t thick.
function axis_to_rest(t) = R * cos(Bevel_angle + half_hollow(t));

// The block is drawn for the thinnest tool, from the line where the wheel meets
// the rest.
d = axis_to_rest(Thickness_min);
xc = R * sin(Bevel_angle + half_hollow(Thickness_min));
hump = R - d;

// Sliding the sole s back along the ramp opens the slot by s and lowers the
// foot by drop * s. What the angle needs isn't quite a straight line, and its
// slope depends a little on the angle, so the block puts the sole at the height
// that splits the difference evenly.
span = Thickness_max - Thickness_min;
over = [for (i = [0:100]) let(s = span * i / 100) drop * s - (d - axis_to_rest(Thickness_min + s))];
foot0 = (max(over) + min(over)) / 2;
function foot_y(s) = foot0 - drop * s;
// The bevel a tool gets with the slot open by s: the chord between where the
// tool's two faces meet the wheel.
function bevel_at(s) = let(t = Thickness_min + s, a = d + foot_y(s)) atan2(t, sqrt(R * R - a * a) - sqrt(R * R - (a + t) * (a + t)));
miss_angle = max([for (i = [0:100]) abs(bevel_at(span * i / 100) - Bevel_angle)]);

// The sole's front stays at least 3 mm behind the wheel at every setting.
function wheel_x(y) = xc - sqrt(R * R - (d + y) * (d + y));
wheel_reach = min([for (i = [0:40]) let(s = -margin + (span + 2 * margin) * i / 40) wheel_x(foot_y(s)) + s * cos(Ramp_angle)]);
sole_front = min(foot_end - sole_gap, wheel_reach - 3);
sole_to_wheel = min([for (i = [0:20]) let(s = -margin + (span + 2 * margin) * i / 20)
    wheel_x(foot_y(s)) - (sole_front - s * cos(Ramp_angle))]);

// The sole's corners in the block's coordinates, at the thinnest setting.
O = [sole_front, foot0];
F = O + sF;
U = O + sU;
C = O + sC;
E = U + Thickness_min * uf;                                   // foot of the block's jaw
T = F + ((foot_end - sole_front) / cos(Ramp_angle)) * uf;     // where the ramp meets the heel
bearing = sole_ramp - Thickness_max - margin;                 // ramp left under the block at the thickest setting

H = max(hump + Roof, T[1] + tail_min);
roof_h = H - hump;
J = E + ((H - E[1]) / cos(Ramp_angle)) * nv;                  // top of the block's jaw
lip = min(Lip_depth, hump - step_h - 1);

// Angles at the wheel's axis from the top of the wheel, positive toward the foot.
phi_s = acos((d + step_h) / R);
phi_n = -Nose_past_crest;

// The side plate under the tail: a fence for the sole, a stop for the tool's
// tip and the seat for the lock. It stays clear of the rest at every setting.
slot_a = C + margin * uf;                  // the bolt at the thinnest setting
slot_b = C - (span + margin) * uf;         // and at the thickest
plate_bottom = foot0 + drop * margin + 0.7;
ear_back = slot_b[0] - washer_r - 1.5;
ear_top = slot_a[1] + washer_r + 1.5;
ear_front = slot_a[0] + washer_r + 1.5;

// The site's checks quote these messages, so each names one concern.
assert(Thickness_max > Thickness_min, "The thickest tool must be thicker than the thinnest.");
assert(bearing >= 8, "The thickness range reaches too far: the block would run off the sole's ramp.");
assert(hump > step_h + 2, "The bevel angle is too low for this wheel: the wheel barely rises above the rest.");
assert(phi_s - phi_n > 3 * pad_deg, "The two pads are too close together. Reach further past the top of the wheel.");
assert(!Lip || lip >= 1.5, "There is no room for the lip at this angle. Turn the lip off.");
assert(sole_to_wheel > 1.2, "The sole would come too close to the wheel.");
assert(pocket_h <= Block_width - 20, "The bolt is too short: it would leave less than 20 mm of sole to clamp.");
assert(bolt_out - washer_t - Nut_thickness >= 0, "The bolt is too short to reach through the knob's nut.");
assert(Knob_diameter / 2 <= Knob_swing, "The knob is too wide: it would rub on the rest.");
assert(Knob_height >= nut_pocket + 6, "The knob is too short to grip above its nut.");
assert(Knob_diameter >= Nut_flats / cos(30) + 12, "The knob is too narrow round its nut.");

// --- Colors ---

block_rgb = [208, 106, 31];
sole_rgb = [61, 90, 128];
knob_rgb = [138, 63, 18];
hardware_rgb = [150, 156, 164];
tool_rgb = [214, 168, 48];
wheel_rgb = [188, 190, 194];
rest_rgb = [96, 92, 110];
// The drawing pass tells touching bodies apart by color, so `i` sets apart
// those that share one.
module paint(rgb, i = 0) color((rgb + (drawing ? [0, 0, i] : [0, 0, 0])) / 255) children();

// --- Shapes ---

function wp(r, phi) = [xc - r * sin(phi), r * cos(phi) - d];
function wheel_arc(r, a0, a1) = let(n = max(1, ceil(abs(a1 - a0) / arc_step))) [for (i = [0:n]) wp(r, a0 + (a1 - a0) * i / n)];

// The block's outline, anticlockwise: the foot of its jaw (chamfered, to clear
// a blob in the corner of the slot), ramp, heel, the run of points facing the
// wheel, roof, and the top of the jaw.
function outline(saddle) = concat([E + 0.5 * nv, E + 0.5 * uf, T, [foot_end, step_h]], saddle,
    wheel_arc(R + roof_h, phi_n, 0), [J + [corner, 0], J - corner * nv]);
body_pts = outline(concat(wheel_arc(R, phi_s, phi_s - pad_deg),
    wheel_arc(R + pad_relief, phi_s - pad_deg, phi_n + pad_deg), wheel_arc(R, phi_n + pad_deg, phi_n)));
lip_pts = Lip ? outline(wheel_arc(R - lip, acos((d + step_h) / (R - lip)), phi_n)) : body_pts;

// An outline's vertex i with its corner rounded to radius r, if it turns left.
function unit(v) = v / norm(v);
function turn(p, i) = let(n = len(p), a = unit(p[i] - p[(i + n - 1) % n]), b = unit(p[(i + 1) % n] - p[i])) atan2(a[0] * b[1] - a[1] * b[0], a * b);
function round_corner(p, i, r) = let(n = len(p), a = unit(p[i] - p[(i + n - 1) % n]), t = turn(p, i),
    start = p[i] - r * tan(t / 2) * a, center = start + r * [-a[1], a[0]], a0 = atan2(-a[0], a[1]))
    [for (k = [0:6]) center + r * [cos(a0 + t * k / 6), sin(a0 + t * k / 6)]];
// The part of the side plate below and behind the block. Its front edge steps
// into the heel, inside the block's own outline.
ear_raw = [[ear_back, plate_bottom], [foot_end, plate_bottom], [foot_end, step_h + 1], [foot_end + 2, step_h + 1],
    [foot_end + 2, T[1] + 2], [ear_front + (ear_top - H), H], [ear_front, ear_top], [ear_back, ear_top]];
ear_pts = [for (i = [0:7]) each (i == 0 || i == 1 || i >= 6) ? round_corner(ear_raw, i, 2) : [ear_raw[i]]];

// An anticlockwise outline moved `by` inward, each edge parallel to itself.
function inset(p, by) = let(n = len(p)) [for (i = [0:n - 1])
    let(a = unit(p[i] - p[(i + n - 1) % n]), b = unit(p[(i + 1) % n] - p[i]), na = [-a[1], a[0]], nb = [-b[1], b[0]])
    p[i] + by * (na + nb) / (1 + na * nb)];

// An extrusion whose first two 0.2 mm layers are drawn in, so a spread first
// layer can't hold a reference face off its seat. The layers overlap, each
// inside the next. The drawings leave the two small steps out.
module stack(p, h) if (drawing) linear_extrude(h) polygon(p); else {
    linear_extrude(min(h, 1)) polygon(inset(p, 0.4));
    translate([0, 0, 0.2]) linear_extrude(min(h, 1) - 0.2) polygon(inset(p, 0.2));
    translate([0, 0, 0.4]) linear_extrude(h - 0.4) polygon(p);
}

// --- Printed parts, with the side plate on the left ---

module block_left() difference() {
    union() {
        stack(lip_pts, Plate_thickness);
        stack(ear_pts, Plate_thickness);
        translate([0, 0, Plate_thickness - 1]) linear_extrude(Block_width + 1) polygon(body_pts);
    }
    // The lock's slot, parallel to the ramp.
    hull() for (p = [slot_a, slot_b]) translate([p[0], p[1], -1]) cylinder(d = hole, h = Plate_thickness + 2);
    // Room for the wheel's corner where the saddle meets the lip.
    if (Lip) intersection() {
        translate([xc, -d, Plate_thickness]) cylinder(h = corner_relief, r1 = R + corner_relief, r2 = R, $fn = 180);
        translate([foot_end + 0.01, step_h + 0.01, Plate_thickness - 1]) cube([2 * R, 2 * R, corner_relief + 2]);
    }
}

module sole_left() difference() {
    stack(sole_pts, Block_width);
    translate([sC[0], sC[1], -1]) cylinder(d = hole, h = Block_width + 2);
    // The bolt head's pocket, in the face away from the side plate.
    translate([sC[0], sC[1], Block_width - pocket_h]) rotate(Ramp_angle + 30) hexagon(pocket_flats, pocket_h + 1);
}

module hexagon(flats, h) cylinder(d = flats / cos(30), h = h, $fn = 6);

function num(v) = v == round(v) ? str(round(v)) : str(v);

// Text on the top face, reading left to right as you face the wheel.
module marks() {
    s = min(1, Block_width / 70);
    side = mirrored ? -1 : 1;
    m = mirrored ? [[0, -1, 0, 0], [0, 0, 1, 0], [-1, 0, 0, 0], [0, 0, 0, 1]]
        : [[0, 1, 0, 0], [0, 0, 1, 0], [1, 0, 0, 0], [0, 0, 0, 1]];
    mid = (xc + J[0]) / 2;
    for (row = [[str(num(Bevel_angle), "°"), 12 * s, mid + 4 * s],
            [str(num(Thickness_min), "–", num(Thickness_max), " mm tools"), 5.5 * s, mid - 6.5 * s],
            [str("Ø", num(Wheel_diameter), " wheel"), 5.5 * s, mid - 16 * s]])
        translate([side * row[2], H, Plate_thickness + Block_width / 2]) multmatrix(m)
            translate([0, 0, -label_depth]) linear_extrude(label_depth + 0.5)
                text(row[0], size = row[1], font = "Liberation Sans:style=Bold", halign = "center", valign = "baseline", $fn = 12);
}

// The block and the sole as they print, for the side the plate is on.
module block() difference() {
    if (mirrored) mirror([1, 0, 0]) block_left(); else block_left();
    if (Label && !drawing) marks();
}

module sole() if (mirrored) mirror([1, 0, 0]) sole_left(); else sole_left();

// The knob's outline: a circle with a scallop between each pair of lobes, and
// each corner between them rounded by an arc tangent to both.
lobe_r = 1.5;
knob_r = Knob_diameter / 2;
scallop_r = Knob_diameter * 0.21;
scallop_d = knob_r + scallop_r * 0.45;
// Half the angle a scallop and its rounded corners take up.
scallop_angle = acos((pow(scallop_d, 2) + pow(knob_r - lobe_r, 2) - pow(scallop_r + lobe_r, 2)) / (2 * scallop_d * (knob_r - lobe_r)));
assert(180 / Knob_lobes > scallop_angle, "The knob is too small for this many lobes.");
function polar(r, a) = [r * cos(a), r * sin(a)];
function arc(c, r, a, b, n) = [for (i = [0:n]) c + polar(r, a + (b - a) * i / n)];
// One scallop, centred on +X, from its lower corner to its upper one.
corner_c = polar(knob_r - lobe_r, scallop_angle);
corner_a = atan2(-corner_c[1], scallop_d - corner_c[0]);  // from the corner's center to the scallop's
upper_corner = arc(corner_c, lobe_r, corner_a, scallop_angle, knob_steps);
scallop_half = arc([scallop_d, 0], scallop_r, 180, 180 + corner_a, knob_steps);
scallop = concat([for (i = [knob_steps:-1:0]) [upper_corner[i][0], -upper_corner[i][1]]],
    [for (i = [knob_steps - 1:-1:1]) [scallop_half[i][0], -scallop_half[i][1]]],
    [for (i = [0:knob_steps - 1]) scallop_half[i]], upper_corner);
module knob_outline() {
    lobe = 180 / Knob_lobes - scallop_angle;  // half the angle of a lobe's outer arc
    polygon([for (i = [0:Knob_lobes - 1]) let(a = (i + 0.5) * 360 / Knob_lobes)
        each concat([for (p = scallop) [p[0] * cos(a) - p[1] * sin(a), p[0] * sin(a) + p[1] * cos(a)]],
            [for (k = [1:3]) polar(knob_r, a + scallop_angle + lobe * k / 2)])]);
}

// The knob, its nut pocket in the underside at z=0. The bolt runs right through.
module knob() difference() {
    intersection() {
        linear_extrude(Knob_height) knob_outline();
        rotate_extrude() polygon([[0, 0], [knob_r + 0.5, 0], [knob_r + 0.5, Knob_height - 2], [knob_r - 1.5, Knob_height], [0, Knob_height]]);
    }
    translate([0, 0, -0.01]) hexagon(knob_pocket_flats, nut_pocket + 0.01);
    translate([0, 0, -1]) cylinder(d = hole, h = Knob_height + 2);
}

// --- Assembly ---

// Most parts are drawn with the side plate on the left; a right-hand gauge
// mirrors them across the wheel. The block has its own lettering, so it turns.
module handed() if (mirrored) mirror([0, 0, 1]) children(); else children();

// The lock: the bolt, its head in the sole's pocket, then washer, nut and knob
// outside the side plate. `e` is the separation.
module lock(e) {
    seat = Plate_thickness + Block_width - pocket_h;
    paint(hardware_rgb) translate([0, 0, seat + 1.7 * e]) {
        rotate(Ramp_angle + 30) hexagon(head_flats, head_h);
        translate([0, 0, -Bolt_length]) cylinder(d = bolt_d, h = Bolt_length + 0.01, $fn = hardware_fn);
    }
    paint(hardware_rgb, 2) translate([0, 0, -washer_t - 0.25 * e]) difference() {
        cylinder(d = 12, h = washer_t);
        translate([0, 0, -1]) cylinder(d = bolt_d, h = washer_t + 2, $fn = hardware_fn);
    }
    paint(hardware_rgb, 1) translate([0, 0, -washer_t - Nut_thickness - 0.4 * e]) difference() {
        hexagon(Nut_flats, Nut_thickness);
        translate([0, 0, -1]) cylinder(d = bolt_d, h = Nut_thickness + 2, $fn = hardware_fn);
    }
    paint(knob_rgb) translate([0, 0, -washer_t - nut_proud - 0.65 * e]) mirror([0, 0, 1]) knob();
}

// How far the sole is slid back for a tool t thick, kept within its travel.
function slide(t) = max(-margin, min(span + margin, t - Thickness_min));

// The gauge in its side view's plane. The sole and the lock slide together.
module gauge(s, e) {
    paint(block_rgb) if (mirrored) rotate([0, 180, 0]) block(); else block();
    handed() {
        translate([O[0] - s * uf[0], O[1] - s * uf[1], Plate_thickness + e]) paint(sole_rgb) sole_left();
        translate([C[0] - s * uf[0], C[1] - s * uf[1], 0]) lock(e);
    }
}

// The tool in the slot, the wheel, and a tool rest with a slot for the wheel.
module surroundings(s, e) handed() {
    paint(tool_rgb) translate([U[0] - s * uf[0], U[1] - s * uf[1], Plate_thickness] + 0.5 * e * [nv[0], nv[1], 0])
        rotate(Ramp_angle) cube([Thickness_min + s, 25, 140]);
    paint(wheel_rgb) translate([xc, -d, Plate_thickness]) {
        cylinder(r = R, h = Wheel_width, $fn = 180);
        translate([0, 0, -12]) cylinder(r = 8, h = Wheel_width + 24);
    }
    paint(rest_rgb) translate([0, foot_y(s), 0]) difference() {
        translate([-95, -6, Plate_thickness + Wheel_width / 2 - 50.8]) cube([113, 6, 101.6]);
        translate([-18, -7, Plate_thickness - 1.5]) cube([40, 8, Wheel_width + 3]);
    }
}

// Z up, the wheel's axis along X through the origin, the operator toward -Y.
// The rest is at a typical tilt, with the tool meeting the wheel a little above
// its middle.
module on_wheel(s, e) {
    tilt = 75 - (Bevel_angle - half_hollow(Thickness_min + s));
    rotate([90, 0, 90]) rotate([0, 0, tilt]) translate([-xc, d, 0]) {
        gauge(s, e);
        surroundings(s, e);
    }
}

// --- Build notes ---

function tenth(n) = round(n * 10) / 10;
function hundredth(n) = round(n * 100) / 100;

echo(str("Sets a ", Bevel_angle, "° bevel for tools ", Thickness_min, " to ", Thickness_max, " mm thick on a ", Wheel_diameter,
    " mm wheel. By its geometry the gauge is within ", hundredth(miss_angle), "° across that range; printing and seating add to that."));
echo(str("Lock: one ", Bolt == "M6" ? "M6" : "1/4-20", " hex bolt ", Bolt_length, " mm long, a washer, and a nut pressed into the knob. The bolt reaches ",
    tenth(bolt_out - washer_t - Nut_thickness), " mm past the nut."));
echo(str("The bolt's head sits ", tenth(pocket_h), " mm deep in the sole, in a pocket ", tenth(pocket_flats), " mm across the flats."));
echo(str("The knob's nut pocket is ", hundredth(knob_pocket_flats), " mm across the flats and ", tenth(nut_pocket), " mm deep, so the nut stands ",
    hundredth(nut_proud), " mm proud and bears on the washer."));
echo(str("The sole fits every block with the same ramp angle, block width, side plate and bolt. Print a block for each bevel angle."));

// --- Drawings ---

// Dimensioned drawings, for the site's private $misc_drawing pass: the gauge
// standing on a flat surface at Z=0, closed on the thinnest tool. The side
// view's x becomes Y, its y becomes Z, and its z becomes X.
FRONT = [[1, 0, 0], [0, 0, 1], [0, -1, 0]];    // from the operator's side
TOP = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];       // looking down
RIGHT = [[0, 1, 0], [0, 0, 1], [1, 0, 0]];     // from +X
LEFT = [[0, -1, 0], [0, 0, 1], [-1, 0, 0]];    // from -X
// Sections cut this far off the holes' axes, clear of the facets' corners.
CUT = 0.05;

// Witnesses as [whole mm, millionths], so they survive echo's six significant digits.
function exact(n) = [floor(n), round((n - floor(n)) * 1000000)];
function at(p) = [for (n = p) exact(n)];
function dim(label, a, b, direction, side, tier = 1) = [label, at(a), at(b), direction, side, tier];
function across(label, a, b, side, tier = 1) = dim(label, a, b, "horizontal", side, tier);
function up(label, a, b, side, tier = 1) = dim(label, a, b, "vertical", side, tier);
function line(a, b) = [at(a), at(b)];
function section(depth, crop, breaks = [], notes = [], contacts = []) =
    [exact(depth), [for (n = crop) exact(n)], breaks, notes, contacts];
// A point of the side view, `z` from the side plate's outer face.
hand = mirrored ? -1 : 1;
function w(p, z = 0) = [hand * z, p[0], p[1] - foot0];

module drawings() {
    // The face of the plate, seen square on. Its horizontal sides swap with the hand.
    plate_view = mirrored ? RIGHT : LEFT;
    plate_title = mirrored ? "Right / side plate" : "Left / side plate";
    W = Block_width;
    P = Plate_thickness;
    nose = max([for (p = lip_pts) p[0]]);
    back = O + on_back(sole_top);
    heel = O + on_back(0);
    crown = max(H, ear_top);                   // the block's highest point
    top = max(crown - foot0, sole_top);        // and the gauge's, above the rest
    mid = P + W / 2;
    ends = [hand * 0, hand * (P + W)];
    lo = min(ends);
    hi = max(ends);
    knob_base = -washer_t - nut_proud;
    knob_end = knob_base - Knob_height;
    nut_r = knob_pocket_flats / 2;
    bolt_z = C[1] - foot0;
    seat = P + W - pocket_h;
    echo("PART_DRAWINGS_V1", [
        ["block", "Block", 1, [
            str("The saddle's two pads lie on a ", Wheel_diameter, " mm circle, each ", pad_deg, "° long. Between the pads the saddle stands ", pad_relief, " mm off the wheel."),
            str("The circle's centre is ", hundredth(xc - E[0]), " mm in front of the foot of the jaw and ", hundredth(E[1] + d), " mm below the foot of the jaw."),
            str("The ramp and the lock's slot are at ", Ramp_angle, "° to the rest. The jaw is square to the ramp. The slot is ", hole, " mm wide."),
            "Print the block standing on its side plate, as Block only shows it."
        ], block_rgb / 255, [
            ["side", plate_title, plate_view, [
                across("Length", w([ear_back, plate_bottom]), w([nose, H]), -1, 2),
                across("Slot ends", w(slot_b), w(slot_a), -1, 1),
                up("Height", w([ear_back, plate_bottom]), w([ear_back, crown]), mirrored ? -1 : 1, 2),
                up("Slot rise", w(slot_b), w(slot_a), mirrored ? -1 : 1, 1),
                across("Jaw to crest", w(J), w([xc, H]), 1, 1)
            ]],
            ["front", "Front / operator's side", FRONT, [
                across("Block", w(J, P), w(J, P + W), 1, 1),
                across("Side plate", w([0, plate_bottom], 0), w([0, plate_bottom], P), -1, 1),
                across("Overall", w([0, plate_bottom], 0), w([0, plate_bottom], P + W), -1, 2)
            ]],
            ["body", "A-A / Through the middle of the block", RIGHT, [
                up("Over the wheel", w([xc, hump + pad_relief]), w([xc, H]), 1, 1),
                up("Heel", w([foot_end, step_h]), w([foot_end, H]), 1, 2)
            ], section(hand * mid, [J[0] - 2, step_h - foot0 - 14, nose + 2, top + 2])]
        ]],
        ["sole", "Sole", 1, [
            str("The ramp is at ", Ramp_angle, "° to the foot and the jaw is square to the ramp. One sole fits the blocks for every bevel angle."),
            str("The hex pocket is ", tenth(pocket_flats), " mm across the flats, with two flats square to the ramp."),
            "Print the sole standing on the end that meets the side plate, as Sole only shows it."
        ], sole_rgb / 255, [
            ["side", plate_title, plate_view, [
                across("Foot", w(heel), w(O), -1, 1),
                across("Overall", w(back), w(O), -1, 2),
                across("Bolt to front", w(C), w(F), 1, 1),
                up("Height", w(heel), w(back), mirrored ? -1 : 1, 2),
                up("Bolt height", w(heel), w(C), mirrored ? -1 : 1, 1),
                up("Ramp top", w(O), w(F), mirrored ? 1 : -1, 1)
            ]],
            ["bolt", "A-A / Through the bolt hole", FRONT, [
                across("Width", w(O, P), w(O, P + W), -1, 1),
                across("Pocket depth", w(C, seat), w(C, P + W), 1, 1),
                up("Hole", w(C - [0, hole / 2], P), w(C + [0, hole / 2], P), mirrored ? 1 : -1, 1)
            ], section(-C[0] + CUT, [lo - 1, -1, hi + 1, sole_top + 1])]
        ]],
        ["knob", "Knob", 1, [
            str("Press the nut into the pocket. The nut stands ", hundredth(nut_proud), " mm proud, so the nut bears on the washer and the plastic doesn't."),
            "Print the knob upside down, as Knob only shows it."
        ], knob_rgb / 255, [
            ["below", "Underside", mirrored ? LEFT : RIGHT, [
                across("Across lobes", w(C - [knob_r, 0]), w(C + [knob_r, 0]), -1, 1),
                up("Pocket flats", w(C - [0, nut_r]), w(C + [0, nut_r]), 1, 1)
            ]],
            ["section", "A-A / Through the axis", FRONT, [
                across("Height", w(C - [0, knob_r], knob_base), w(C - [0, knob_r], knob_end), -1, 1),
                across("Pocket depth", w(C + [0, nut_r], knob_base), w(C + [0, nut_r], knob_base - nut_pocket), 1, 1),
                up("Pocket flats", w(C - [0, nut_r], knob_base), w(C + [0, nut_r], knob_base), mirrored ? -1 : 1, 1),
                up("Hole", w(C - [0, hole / 2], knob_end), w(C + [0, hole / 2], knob_end), mirrored ? 1 : -1, 1)
            ], section(-C[0] + CUT, [min(hand * knob_base, hand * knob_end) - 1, bolt_z - knob_r - 1, max(hand * knob_base, hand * knob_end) + 1, bolt_z + knob_r + 1])]
        ]]
    ]);
    echo("DRAWING_V1", ["mm", [
        ["front", "Front / operator's side", FRONT, [
            across("Gauge", w(O, 0), w(O, P + W), -1, 1),
            across("With knob", w([O[0], crown], knob_end), w([O[0], crown], P + W), 1, 1),
            up("Height", w(O, P + W), [w(O, P + W)[0], 0, top], mirrored ? -1 : 1, 1)
        ]],
        ["top", "Top / wheel end up", TOP, [
            up("Length", w([ear_back, 0]), w([nose, 0]), mirrored ? -1 : 1, 1)
        ]],
        ["right", "Right", RIGHT, [
            across("Foot", w(heel), w(O), -1, 1),
            up("Bolt height", w(heel), w(C), -1, 1)
        ]],
        ["joint-longitudinal", "A-A / Across the slot, through the middle of the gauge", RIGHT, [
            across("Foot", w(heel), w(O), -1, 1),
            up("Block top", w(O), w([O[0], H]), 1, 1)
        ], section(hand * mid, [back[0] - 16, -1, nose + 2, top + 2], [], [
            str("The slot is drawn closed on a ", Thickness_min, " mm tool. A thicker tool pushes the sole back down the ramp.")
        ], [line(w(E + 0.5 * uf, mid), w(F, mid))])],
        ["joint-transverse", "B-B / Through the lock bolt", FRONT, [
            across("Bolt", w(C, seat), w(C, seat - Bolt_length), 1, 1),
            across("Sole", w(O, P), w(O, P + W), -1, 1),
            across("Plate", w(O, 0), w(O, P), -1, 2)
        ], section(-C[0] + CUT, [min(hi, lo, hand * knob_end) - 2, -1, max(hi, lo, hand * knob_end) + 2, top + 2], [], [
            "The bolt clamps the sole against the side plate."
        ])]
    ], ["Slot and lock", "Sections through the middle of the gauge and through the lock bolt. Hatching distinguishes the block, the sole, the knob and the hardware.",
        "The block rides on the sole's ramp."]]);
}

if (drawing) {
    drawings();
    rotate([90, 0, 90]) translate([0, -foot0, 0]) gauge(0, 0);
}
else if (View == "assembly") on_wheel(slide(Tool_thickness), Explode / 100 * 60);
else if (View == "block") paint(block_rgb) translate([0, -H / 2, 0]) block();
else if (View == "sole") paint(sole_rgb) translate([hand * upright_w, -sole_top / 2, 0]) sole();
else paint(knob_rgb) translate([0, 0, Knob_height]) rotate([180, 0, 0]) knob();

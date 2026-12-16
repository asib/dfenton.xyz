// Sliding mount for a grinder tool rest
// A 3D-printed slide that goes between a workbench and the Veritas Grinder
// Tool Rest (05M23.01). The base bolts through the bench, the rest bolts to
// the sled, and the sled slides on the base toward and away from the wheel.
// One knob locks the sled.
//
// The sled rests on two 45-degree bevels along the base's top edges and on
// nothing else. The lock pulls the sled down onto both bevels at once, which
// centres the sled and leaves no side play, whatever size the parts print at.
// A printing error only changes how high the sled rides.
//
// Printed parts: one base, sled, knob and shoe, and four pads. The shoe rides
// in a channel under the base, holds the lock bolt's hex head so the bolt
// can't turn, and spreads the bolt's pull over the channel's lips. The pads go
// under the bench, between the wood and the bench bolts' nuts.
//
// All dimensions are millimetres. Z is up and the bench top is Z=0. The wheel
// end of the base is at Y=0 and the operator stands toward -Y.
//
// Each single-part view shows the part as it prints, upside down with the
// face that matters on the bed. None of the parts needs supports.

/* [View] */
// Assembly shows the mount on a patch of bench, with the bolts and the foot of the tool rest for reference. The other views are the parts to print.
View = "assembly"; // [assembly:Assembly, base:Base only (print one), sled:Sled only (print one), knob:Knob only (print one), shoe:Shoe only (print one), pad:Pad only (print four)]
// Separation of the assembly's parts, in percent. Zero is assembled.
Explode = 0; // [0:1:100]
// How far the sled is pulled back from the wheel, in percent of its travel.
Sled_position = 0; // [0:1:100]

/* [Travel] */
// How far the sled slides. The base grows with the travel, so the space in front of your grinder limits it.
Travel = 55; // [20:1:120]

/* [Tool rest foot] */
// Distance between the two hold-down bolts. The tool rest's instructions give 1 1/8 inches (28.575 mm).
Stud_spacing = 28.575; // [20:0.005:50]
// From the foot's row of slots to its edge nearest you.
Foot_front = 19.5; // [5:0.05:60]
// From the foot's row of slots to its edge nearest the wheel, behind the upright.
Foot_back = 36.65; // [5:0.05:80]
// Thickness of the foot.
Foot_thickness = 8; // [3:0.5:14]
// Width of the foot, for the reference model only.
Foot_width = 60; // [30:1:90]
// Sled left clear behind the foot, and between the foot and the knob.
Foot_margin = 3; // [0:0.5:20]

/* [Bench] */
// Bolts go through the bench with nuts underneath, so the base can be loosened and squared to the wheel. Wood screws can't be adjusted.
Bench_fixing = "bolts"; // [bolts:M6 bolts through the bench, screws:Wood screws]
// Thickness of the bench top.
Bench_thickness = 19; // [10:0.5:60]
// Length of the four bench bolts under the head.
Bench_bolt_length = 40; // [20:5:100]
// Diameter of the pads under the bench. They cover the oversize holes the bolts come through.
Pad_diameter = 32; // [20:1:50]
// Thickness of the pads under the bench.
Pad_thickness = 3; // [2:0.2:6]
// Clearance hole for the wood screws. A #9 screw is about 4.5 mm.
Screw_hole = 5; // [3:0.1:7]
// Diameter of the seats that sink the screws' heads below the base's top.
Screw_seat = 12; // [8:0.5:16]
// Plastic left under each screw's head.
Screw_floor = 5; // [3:0.2:10]

/* [Base] */
// Width of the base.
Base_width = 80; // [70:1:120]
// Plastic over the channel the shoe runs in. The lock pulls up on it.
Lip = 6; // [5:0.2:10]

/* [Slide] */
// Height of the 45-degree bevels the sled rests on.
Bevel = 4; // [2:0.2:6]
// Gap left between the flat faces of the sled and the base, so that only the bevels touch. Parts printed up to twice this too wide or too narrow still seat on the bevels.
Seat_gap = 0.3; // [0.2:0.1:1.5]
// Gap between each skirt and the side of the base. The skirts don't guide the sled.
Skirt_gap = 0.5; // [0.2:0.05:1]
// Thickness of the skirts.
Skirt_thickness = 5; // [3:0.5:10]
// How far the skirts reach down the sides of the base.
Skirt_drop = 8; // [5:0.5:20]
// Thickness of the sled under the tool rest.
Sled_thickness = 12.4; // [10:0.2:25]

/* [Shoe] */
// Width of the shoe.
Shoe_width = 18; // [14:0.5:26]
// Length of the shoe.
Shoe_length = 26; // [16:1:40]
// Plastic between the lock bolt's head and the channel's lips.
Shoe_floor = 3; // [2:0.2:6]

/* [Knob] */
// Diameter across the knob's lobes.
Knob_diameter = 38; // [24:1:60]
// Height of the knob.
Knob_height = 20; // [14:1:30]
// Number of lobes.
Knob_lobes = 6; // [3:1:7]

/* [Hardware] */
// Width of the M6 bolt heads across the flats. The standard size is 10 mm, but many are smaller; measure yours.
Head_flats = 9.46; // [8:0.01:11]
// Height of the bolt heads.
Head_height = 4; // [2.5:0.1:6]
// Added to the head width for the pockets, so the heads slip in.
Head_clearance = 0.3; // [0.1:0.05:0.6]
// Width across the flats of the nut pressed into the knob.
Nut_flats = 9.83; // [8:0.01:11]
// Thickness of that nut.
Nut_thickness = 4.86; // [3:0.01:8]
// Added to the nut width for the knob's pocket, so the nut presses in.
Nut_clearance = 0.15; // [0:0.05:0.5]
// Thickness of the washers. Zero if you use none.
Washer_thickness = 1.6; // [0:0.1:3]
// Clearance hole for the M6 bolts.
Bolt_hole = 6.5; // [6.2:0.1:8]
// Length of the lock bolt under the head.
Lock_bolt_length = 40; // [25:5:60]
// Length of the two bolts that hold the tool rest. They stand up through the sled as studs.
Stud_length = 30; // [20:5:60]

/* [Hidden] */

// The assembly view uses fewer facets than the printed parts. The drawings
// use the printed parts' facets, whatever the View.
drawing = !is_undef($misc_drawing) && $misc_drawing;
$fn = View == "assembly" && !drawing ? 36 : 72;
eps = 0.01;

bolt_d = 6;
corner = 3;
// The bench fixings sit this far in from the base's ends and sides.
fixing_end = 14;
fixing_side = 12;
// One layer left across each bench bolt's hole, so the pocket's floor prints
// as a bridge. Push the bolt through the skin the first time.
skin = 0.28;
hardware_fn = 24;
knob_steps = 6;  // along each arc of the knob's outline
// Space round the shoe in its channel, and between the shoe and the bench.
shoe_gap = 0.4;
bolts = Bench_fixing == "bolts";

// --- Derived sizes ---

shoe_height = Shoe_floor + Head_height;
channel_depth = shoe_height + shoe_gap;
channel_width = Shoe_width + shoe_gap;
channel_length = Travel + Shoe_length + 1.2;
base_height = Lip + channel_depth;
sled_width = Base_width + 2 * Skirt_gap + 2 * Skirt_thickness;
sled_height = Sled_thickness + Skirt_drop;

// Distances from the sled's wheel end, toward the operator.
stud_row = Foot_margin + Foot_back;
lock_row = ceil(stud_row + Foot_front + Foot_margin + Knob_diameter / 2);
sled_length = lock_row + Knob_diameter / 2 + 3;
base_length = sled_length + Travel;

// The sled's flat underside, above the bench, when the sled is on the bevels.
sled_z = base_height + Seat_gap;
rest_z = sled_z + Sled_thickness;

// Head pockets: a whole number of 0.2 mm layers, deep enough to bury a head.
head_pocket = ceil((Head_height + 0.25) / 0.2 - 0.001) * 0.2;
pocket_flats = Head_flats + Head_clearance;
pocket_corners = pocket_flats / cos(30);

// The knob's nut pocket is a little shallower than the nut, so the nut and not
// the plastic bears on the washer.
nut_pocket = floor((Nut_thickness - 0.5) / 0.2 + 0.001) * 0.2;
nut_proud = Nut_thickness - nut_pocket;
knob_pocket_flats = Nut_flats + Nut_clearance;

// How far each stud stands above the sled, and above its nut.
stud_stand = Stud_length - (Sled_thickness - head_pocket);
stud_spare = stud_stand - Foot_thickness - Washer_thickness - Nut_thickness;
// How far the lock bolt stands above its washer.
lock_stand = Lock_bolt_length - Shoe_floor - Lip - Seat_gap - Sled_thickness - Washer_thickness;
// The thickest bench the bench bolts reach through, pad and nut included.
longest_bench = Bench_bolt_length - (base_height - head_pocket) - Pad_thickness - Nut_thickness;

seat_cone = (Screw_seat - Screw_hole) / 2;
fixing_x = Base_width / 2 - fixing_side;
fixings = [for (x = [-1, 1], y = [fixing_end, base_length - fixing_end]) [x * fixing_x, -y]];

function tenth(n) = round(n * 10) / 10;

assert(stud_spare >= 0, "The tool rest's bolts are too short to reach through their nuts.");
assert(lock_stand >= Nut_thickness, "The lock bolt is too short to reach through the knob's nut.");
assert(!bolts || Bench_thickness <= longest_bench, "The bench bolts are too short for this bench.");
assert(Sled_thickness - head_pocket >= 7.9, "The sled is too thin over the tool rest's bolt heads.");
assert(Stud_spacing / 2 - pocket_corners / 2 >= Bolt_hole / 2 + 2, "The tool rest's bolts are too close together for their heads.");
assert(Stud_spacing / 2 + pocket_corners / 2 + 3 <= Base_width / 2 - Bevel - Seat_gap, "The tool rest's bolts are too far apart for this base.");
assert(Skirt_drop <= base_height - 1, "The skirts would touch the bench.");
assert(Skirt_drop >= Bevel + Seat_gap + Skirt_gap + 1, "The skirts are too short to carry the bevels.");
assert(!bolts || fixing_side - Bevel - pocket_flats / 2 >= 2.5, "The bevels cut too close to the bench bolts' pockets.");
assert(bolts || fixing_side - Bevel - Screw_seat / 2 >= 1.5, "The bevels cut too close to the screws' seats.");
assert(bolts || Screw_floor + seat_cone + 3 <= base_height, "The base is too thin to sink the screws' heads.");
assert(bolts || Screw_seat > Screw_hole, "The screws' seats must be wider than their holes.");
assert(Shoe_width >= pocket_corners + 4, "The shoe is too narrow for the bolt's head.");
assert(Shoe_length >= pocket_corners + 4, "The shoe is too short for the bolt's head.");
assert(fixing_x - (bolts ? pocket_corners : Screw_seat) / 2 >= channel_width / 2 + 3,
    "The bench fixings are too close to the shoe's channel. Widen the base.");
assert(180 / Knob_lobes > scallop_angle, "The knob is too small for this many lobes.");
assert(scallop_d - scallop_r - knob_pocket_flats / cos(30) / 2 >= 3, "The knob is too small round its nut.");

// --- Colors ---

base_rgb = [61, 90, 128];
sled_rgb = [208, 106, 31];
knob_rgb = [138, 63, 18];
shoe_rgb = [214, 168, 48];
pad_rgb = [42, 140, 126];
hardware_rgb = [150, 156, 164];
foot_rgb = [96, 92, 110];
bench_rgb = [205, 184, 148];
// The drawing pass tells touching bodies apart by color, so `i` sets apart
// those that share one.
module paint(rgb, i = 0) color((rgb + (drawing ? [0, 0, i] : [0, 0, 0])) / 255) children();

// --- Shapes ---

// The outline of a rounded rectangle centred on X, from Y=-y toward the
// operator, anticlockwise from above.
function rounded(w, l, r, y = 0) = [for (c = [[1, 0, 0], [-1, 0, 90], [-1, -1, 180], [1, -1, 270]], i = [0:$fn / 4])
    [c[0] * (w / 2 - r), -y + (c[1] == 0 ? -r : r - l)] + r * [cos(c[2] + 360 * i / $fn), sin(c[2] + 360 * i / $fn)]];

// A solid through outlines at rising heights, as [z, outline] pairs. The
// outlines run parallel, so each side is flat. The engine's hull() of two
// extrusions isn't closed at every size.
module rings(levels) {
    n = len(levels[0][1]);
    polyhedron(points = [for (l = levels, q = l[1]) [q[0], q[1], l[0]]], faces = concat(
        [[for (i = [0:n - 1]) i], [for (i = [n - 1:-1:0]) (len(levels) - 1) * n + i]],
        [for (k = [0:len(levels) - 2], i = [0:n - 1]) [k * n + i, (k + 1) * n + i, (k + 1) * n + (i + 1) % n, k * n + (i + 1) % n]]));
}

// A slab with rounded corners and a chamfer round its top.
module slab(w, l, h, r, chamfer) rings([[0, rounded(w, l, r)], [h - chamfer, rounded(w, l, r)],
    [h, rounded(w - 2 * chamfer, l - 2 * chamfer, max(r - chamfer, 0.1), chamfer)]]);

// A round-ended slot from the origin, `l` toward the operator.
module stadium(w, l) hull() {
    circle(d = w);
    translate([0, -l]) circle(d = w);
}

module hexagon(flats, h) cylinder(d = flats / cos(30), h = h, $fn = 6);

// --- Printed parts, as they sit in the assembly ---

// The base, on the bench.
module base() difference() {
    // The two long top edges are the bevels; the ends keep a small chamfer.
    rings([[0, rounded(Base_width, base_length, corner)], [base_height - Bevel, rounded(Base_width, base_length, corner)],
        [base_height, rounded(Base_width - 2 * Bevel, base_length - 1.6, corner - 0.8, 0.8)]]);
    // Slot for the lock bolt, with a lead-in at the top that starts inside the
    // slot, so the two cuts share no edges.
    translate([0, -lock_row, -1]) linear_extrude(base_height + 2) stadium(Bolt_hole, Travel);
    translate([0, -lock_row, base_height - 0.7]) hull()
        for (y = [0, -Travel]) translate([0, y, 0]) cylinder(d1 = Bolt_hole - 0.4, d2 = Bolt_hole + 1.6, h = 1);
    // Channel for the shoe.
    translate([-channel_width / 2, -lock_row + Shoe_length / 2 + 0.6 - channel_length, -1])
        cube([channel_width, channel_length, channel_depth + 1]);
    for (p = fixings) translate([p[0], p[1], 0]) {
        if (bolts) {
            translate([0, 0, -1]) cylinder(d = Bolt_hole, h = base_height - head_pocket - skin + 1);
            translate([0, 0, base_height - head_pocket]) rotate(30) hexagon(pocket_flats, head_pocket + 1);
        } else rotate_extrude() polygon([[0, -1], [Screw_hole / 2, -1], [Screw_hole / 2, Screw_floor],
            [Screw_seat / 2, Screw_floor + seat_cone], [Screw_seat / 2, base_height + 1], [0, base_height + 1]]);
    }
}

// Half the width of the sled's flat underside, between its two bevels.
seat_half = Base_width / 2 - Bevel - Seat_gap;
skirt_half = Base_width / 2 + Skirt_gap;

// The sled, its flat underside at Z=0 and its wheel end at Y=0.
module sled() difference() {
    translate([0, 0, -Skirt_drop]) slab(sled_width, sled_length, sled_height, corner, 1);
    // The channel over the base: flat on top, then the two bevels, then clear
    // of the base's sides.
    translate([0, 1, 0]) rotate([90, 0, 0]) linear_extrude(sled_length + 2) polygon([
        [-skirt_half, -Skirt_drop - 1], [skirt_half, -Skirt_drop - 1], [skirt_half, seat_half - skirt_half],
        [seat_half, 0], [-seat_half, 0], [-skirt_half, seat_half - skirt_half]]);
    translate([0, -lock_row, -1]) cylinder(d = Bolt_hole, h = Sled_thickness + 2);
    for (x = [-1, 1]) translate([x * Stud_spacing / 2, -stud_row, 0]) {
        translate([0, 0, -1]) cylinder(d = Bolt_hole, h = Sled_thickness + 2);
        translate([0, 0, -eps]) hexagon(pocket_flats, head_pocket + eps);
    }
}

// The shoe, hanging from the face that bears on the lips at Z=0.
module shoe() difference() {
    translate([0, Shoe_length / 2, -shoe_height]) slab(Shoe_width, Shoe_length, shoe_height, 1, 0.5);
    translate([0, 0, -shoe_height - 1]) cylinder(d = Bolt_hole, h = shoe_height + 2);
    translate([0, 0, -shoe_height - eps]) hexagon(pocket_flats, Head_height + eps);
}

// The knob's outline: a circle with a scallop between each pair of lobes, and
// each corner between them rounded by an arc tangent to both.
lobe_r = 1.5;
knob_r = Knob_diameter / 2;
scallop_r = Knob_diameter * 0.21;
scallop_d = knob_r + scallop_r * 0.45;
// Half the angle a scallop and its rounded corners take up.
scallop_angle = acos((pow(scallop_d, 2) + pow(knob_r - lobe_r, 2) - pow(scallop_r + lobe_r, 2)) / (2 * scallop_d * (knob_r - lobe_r)));
function polar(r, a) = [r * cos(a), r * sin(a)];
// Points along an arc, both ends included.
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

// The knob, its nut pocket in the underside at Z=0. The hole goes right
// through, so a longer bolt just shows on top.
module knob() difference() {
    intersection() {
        linear_extrude(Knob_height) knob_outline();
        rotate_extrude() polygon([[0, 0], [Knob_diameter / 2 + 0.5, 0], [Knob_diameter / 2 + 0.5, Knob_height - 2],
            [Knob_diameter / 2 - 1.5, Knob_height], [0, Knob_height]]);
    }
    translate([0, 0, -eps]) hexagon(knob_pocket_flats, nut_pocket + eps);
    translate([0, 0, -1]) cylinder(d = Bolt_hole, h = Knob_height + 2);
}

module pad() difference() {
    cylinder(d = Pad_diameter, h = Pad_thickness);
    translate([0, 0, -1]) cylinder(d = Bolt_hole, h = Pad_thickness + 2);
}

// --- Reference parts ---

// A hex bolt, its shank hanging down from the head's bearing face at Z=0.
module hex_bolt(length) {
    hexagon(Head_flats, Head_height);
    translate([0, 0, -length]) cylinder(d = bolt_d, h = length + eps, $fn = hardware_fn);
}

// Nuts and washers are drawn with bores at the bolt's diameter, so they touch.
module nut() difference() {
    hexagon(Nut_flats, Nut_thickness);
    translate([0, 0, -1]) cylinder(d = bolt_d, h = Nut_thickness + 2, $fn = hardware_fn);
}

module washer() if (Washer_thickness > 0) difference() {
    cylinder(d = 12, h = Washer_thickness);
    translate([0, 0, -1]) cylinder(d = bolt_d, h = Washer_thickness + 2, $fn = hardware_fn);
}

// The tool rest's foot, drawn from a photo: an L with its upright on the wheel
// side and its two slots in a row in front. Only its depth and thickness are
// measured.
module foot() {
    upright = 9;
    reach = min(Foot_front, Foot_back - upright);
    difference() {
        translate([-Foot_width / 2, -Foot_front, 0]) cube([Foot_width, Foot_front + Foot_back, Foot_thickness]);
        for (x = [-1, 1]) translate([x * Stud_spacing / 2, 0, -1]) linear_extrude(Foot_thickness + 2) hull()
            for (s = [-1, 1]) translate([3 * s, 0]) circle(d = 7);
    }
    translate([0, reach + upright / 2, Foot_thickness]) linear_extrude(46 - Foot_thickness, scale = [0.8, 1], slices = 1)
        square([Foot_width, upright], center = true);
}

module bench() difference() {
    translate([-sled_width / 2 - 20, -base_length - 15, -Bench_thickness]) cube([sled_width + 40, base_length + 30, Bench_thickness]);
    // Oversize holes, so the base can be nudged square before it's tightened.
    if (bolts) for (p = fixings) translate([p[0], p[1], -Bench_thickness - 1]) cylinder(d = 10, h = Bench_thickness + 2);
}

// --- Assembly ---

// Everything that rides on the sled, then everything that stays on the bench.
// `e` is the separation: 0 is assembled.
module assembly(e, reference = true) {
    slide = drawing ? 0 : -Travel * Sled_position / 100;
    paint(base_rgb) base();
    translate([0, slide, 0]) {
        translate([0, 0, sled_z + 1.4 * e]) {
            paint(sled_rgb) sled();
            for (x = [-1, 1]) translate([x * Stud_spacing / 2, -stud_row, 0])
                paint(hardware_rgb) translate([0, 0, head_pocket - 0.3 * e]) mirror([0, 0, 1]) hex_bolt(Stud_length);
            if (reference) translate([0, -stud_row, Sled_thickness + 0.8 * e]) {
                paint(foot_rgb) foot();
                for (x = [-1, 1]) translate([x * Stud_spacing / 2, 0, Foot_thickness + 0.3 * e]) paint(hardware_rgb) {
                    washer();
                    translate([0, 0, Washer_thickness]) nut();
                }
            }
        }
        translate([0, -lock_row, 0]) {
            paint(shoe_rgb) translate([0, 0, channel_depth - 0.6 * e]) shoe();
            paint(hardware_rgb) translate([0, 0, channel_depth - Shoe_floor - 0.95 * e]) mirror([0, 0, 1]) hex_bolt(Lock_bolt_length);
            paint(hardware_rgb, 2) translate([0, 0, rest_z + 2 * e]) washer();
            paint(hardware_rgb, 1) translate([0, 0, rest_z + Washer_thickness + 2.15 * e]) nut();
            paint(knob_rgb) translate([0, 0, rest_z + Washer_thickness + nut_proud + 2.5 * e]) knob();
        }
    }
    if (reference) paint(bench_rgb) translate([0, 0, -2 * e]) bench();
    if (bolts) for (i = [0:3]) translate([fixings[i][0], fixings[i][1], 0]) {
        paint(hardware_rgb) translate([0, 0, base_height - head_pocket + e]) hex_bolt(Bench_bolt_length);
        paint(pad_rgb, i) translate([0, 0, -Bench_thickness - Pad_thickness - 2.4 * e]) pad();
        paint(hardware_rgb, 1) translate([0, 0, -Bench_thickness - Pad_thickness - Nut_thickness - 2.7 * e]) nut();
    }
}

// A part turned over as it prints, centred on the bed.
module printed(length, height) translate([0, -length / 2, height]) rotate([180, 0, 0]) children();

// --- Build notes ---

echo(str("The mount needs ", base_length, " mm of bench in front of the grinder and is ", sled_width,
    " mm wide. The tool rest sits ", tenth(rest_z), " mm higher than on the bare bench."));
echo(str("Lock: one M6 x ", Lock_bolt_length, " hex bolt and one nut, pressed into the knob."));
echo(str("Tool rest: two M6 x ", Stud_length, " hex bolts and nuts. They stand ", tenth(stud_stand),
    " mm above the sled, ", tenth(stud_spare), " mm past their nuts."));
if (bolts) echo(str("Bench: four M6 x ", Bench_bolt_length, " hex bolts and nuts, for a bench up to ", tenth(longest_bench),
    " mm thick. Drill the bench 10 mm, ", 2 * fixing_x, " mm by ", base_length - 2 * fixing_end, " mm between centres."));
else echo(str("Bench: four wood screws, ", 2 * fixing_x, " mm by ", base_length - 2 * fixing_end, " mm between centres."));
echo(str("Pockets: ", pocket_flats, " mm across the flats for the bolt heads and ", knob_pocket_flats, " mm for the knob's nut."));
echo(str("Print: base ", Base_width, " x ", base_length, " x ", tenth(base_height), " mm, sled ", sled_width, " x ", sled_length,
    " x ", tenth(sled_height), " mm, knob, shoe", bolts ? " and four pads." : "."));

// --- Drawings ---

// Dimensioned drawings, for the site's private $misc_drawing pass. Part sheets
// take each part where it sits in the assembly.
FRONT = [[1, 0, 0], [0, 0, 1], [0, -1, 0]];    // from the operator's side
TOP = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];       // looking down, wheel end up
RIGHT = [[0, 1, 0], [0, 0, 1], [1, 0, 0]];     // from +X, wheel end to the right
BELOW = [[-1, 0, 0], [0, 1, 0], [0, 0, -1]];   // looking up, wheel end up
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

lock_y = -lock_row;
stud_y = -stud_row;
end_y = -base_length;
half = Base_width / 2;
sled_half = sled_width / 2;
channel_top = -lock_row + Shoe_length / 2 + 0.6;   // the channel's wheel end
knob_z = rest_z + Washer_thickness + nut_proud;
knob_top = knob_z + Knob_height;
bolt_r = Bolt_hole / 2;
flat_r = pocket_flats / 2;
fixing_label = bolts ? "Bench bolts" : "Bench screws";

module part_drawings() {
    slot_mid = lock_row + Travel / 2;
    pocket_z = base_height - head_pocket;
    seat_drop = skirt_half - seat_half;
    stud_x = Stud_spacing / 2;
    shoe_z = channel_depth - shoe_height;
    nut_r = knob_pocket_flats / 2;
    pad_z = -Bench_thickness - Pad_thickness;
    pad_x = -fixing_x;
    pad_y = -fixing_end;
    echo("PART_DRAWINGS_V1", concat([
        ["base", "Base", 1, [
            "The sled rests on the two 45-degree bevels along the long top edges. Print the base upside down, as Base only shows it, so the top prints on the bed.",
            "Dashed lines mark the shoe's channel in the underside.",
            bolts ? str("A skin ", skin, " mm thick is left across each bolt hole under its pocket, so the pocket's floor prints as a bridge. Push the bolt through the skin.")
                : "Each seat sinks a wood screw's head below the top, where the sled passes over it."
        ], base_rgb / 255, [
            ["top", "Top / wheel end up", TOP, [
                across("Width", [-half, end_y, 0], [half, end_y, 0], -1, 2),
                across(fixing_label, [-fixing_x, end_y + fixing_end, 0], [fixing_x, end_y + fixing_end, 0], -1, 1),
                up("Length", [-half, 0, 0], [-half, end_y, 0], -1, 2),
                up(fixing_label, [-fixing_x, -fixing_end, 0], [-fixing_x, end_y + fixing_end, 0], -1, 1),
                up("Slot from end", [half, 0, 0], [bolt_r, lock_y + bolt_r, 0], 1, 1),
                up("Slot", [bolt_r, lock_y + bolt_r, 0], [bolt_r, lock_y - Travel - bolt_r, 0], 1, 2),
                up("Channel", [channel_width / 2, channel_top, 0], [channel_width / 2, channel_top - channel_length, 0], 1, 3)
            ], [], [
                line([-channel_width / 2, channel_top, 0], [channel_width / 2, channel_top, 0]),
                line([-channel_width / 2, channel_top - channel_length, 0], [channel_width / 2, channel_top - channel_length, 0]),
                line([-channel_width / 2, channel_top, 0], [-channel_width / 2, channel_top - channel_length, 0]),
                line([channel_width / 2, channel_top, 0], [channel_width / 2, channel_top - channel_length, 0])
            ]],
            ["channel", "A-A / Across the slot", FRONT, [
                across("Flat top", [-half + Bevel, 0, base_height], [half - Bevel, 0, base_height], 1, 1),
                across("Channel", [-channel_width / 2, 0, 0], [channel_width / 2, 0, 0], -1, 1),
                up("Bevel", [half - Bevel, 0, base_height], [half, 0, base_height - Bevel], 1, 1),
                up("Height", [half, 0, 0], [half - Bevel, 0, base_height], 1, 2),
                up("Channel depth", [-channel_width / 2, 0, 0], [-channel_width / 2, 0, channel_depth], -1, 1),
                up("Lip", [-channel_width / 2, 0, channel_depth], [-half + Bevel, 0, base_height], -1, 2)
            ], section(slot_mid, [-half - 1, -1, half + 1, base_height + 1])],
            ["fixing", bolts ? "B / Bench bolt pocket" : "B / Screw seat", FRONT, bolts ? [
                across("Pocket flats", [fixing_x - flat_r, 0, base_height], [fixing_x + flat_r, 0, base_height], 1, 1),
                across("Hole", [fixing_x - bolt_r, 0, 0], [fixing_x + bolt_r, 0, 0], -1, 1),
                up("Pocket depth", [fixing_x - flat_r, 0, pocket_z], [fixing_x - flat_r, 0, base_height], -1, 1)
            ] : [
                across("Seat", [fixing_x - Screw_seat / 2, 0, base_height], [fixing_x + Screw_seat / 2, 0, base_height], 1, 1),
                across("Hole", [fixing_x - Screw_hole / 2, 0, 0], [fixing_x + Screw_hole / 2, 0, 0], -1, 1),
                up("Floor", [fixing_x - Screw_hole / 2, 0, 0], [fixing_x - Screw_hole / 2, 0, Screw_floor], -1, 1)
            ], section(fixing_end + CUT, [fixing_x - 12, -1, half + 1, base_height + 1], ["left"])]
        ]],
        ["sled", "Sled", 1, [
            "The two 45-degree faces inside the skirts sit on the base's bevels. Nothing else touches the base.",
            "The tool rest's two bolts go in from below, heads in the hex pockets, and stand up through the sled as studs.",
            "Print the sled upside down, as Sled only shows it."
        ], sled_rgb / 255, [
            ["below", "Underside / wheel end up", BELOW, [
                across("Width", [-sled_half, -sled_length, 0], [sled_half, -sled_length, 0], -1, 1),
                across("Stud spacing", [-stud_x, stud_y, 0], [stud_x, stud_y, 0], 1, 1),
                up("Length", [sled_half, 0, 0], [sled_half, -sled_length, 0], -1, 2),
                up("Studs from end", [sled_half, 0, 0], [stud_x, stud_y, 0], -1, 1),
                up("Lock from end", [-sled_half, 0, 0], [-bolt_r, lock_y, 0], 1, 1)
            ]],
            ["across", "A-A / Across the lock hole", FRONT, [
                across("Flat underside", [-seat_half, 0, sled_z], [seat_half, 0, sled_z], -1, 1),
                across("Between skirts", [-skirt_half, 0, sled_z - Skirt_drop], [skirt_half, 0, sled_z - Skirt_drop], -1, 2),
                up("Thickness", [sled_half, 0, sled_z], [sled_half, 0, rest_z], 1, 1),
                up("Overall", [sled_half, 0, sled_z - Skirt_drop], [sled_half, 0, rest_z], 1, 2),
                up("Bevel", [-seat_half, 0, sled_z], [-skirt_half, 0, sled_z - seat_drop], -1, 1)
            ], section(lock_row + CUT, [-sled_half - 1, sled_z - Skirt_drop - 1, sled_half + 1, rest_z + 1])],
            ["stud", "B / Bolt head pocket", RIGHT, [
                across("Pocket flats", [0, stud_y - flat_r, sled_z], [0, stud_y + flat_r, sled_z], -1, 1),
                across("Hole", [0, stud_y - bolt_r, rest_z], [0, stud_y + bolt_r, rest_z], 1, 1),
                up("Pocket depth", [0, stud_y + flat_r, sled_z], [0, stud_y + flat_r, sled_z + head_pocket], 1, 1)
            ], section(stud_x + CUT, [stud_y - 12, sled_z - 1, stud_y + 12, rest_z + 1], ["left", "right"])]
        ]],
        ["knob", "Knob", 1, [
            str("Press an M6 nut into the pocket. The nut stands ", tenth(nut_proud), " mm proud, so the nut bears on the washer and the plastic doesn't."),
            "Print the knob upside down, as Knob only shows it."
        ], knob_rgb / 255, [
            ["below", "Underside", BELOW, [
                across("Across lobes", [-knob_r, lock_y, 0], [knob_r, lock_y, 0], -1, 1),
                up("Pocket flats", [0, lock_y - nut_r, 0], [0, lock_y + nut_r, 0], 1, 1)
            ]],
            ["section", "A-A / Through the axis", RIGHT, [
                across("Pocket flats", [0, lock_y - nut_r, knob_z], [0, lock_y + nut_r, knob_z], -1, 1),
                across("Hole", [0, lock_y - bolt_r, knob_top], [0, lock_y + bolt_r, knob_top], 1, 1),
                up("Height", [0, lock_y + nut_r, knob_z], [0, lock_y + bolt_r, knob_top], 1, 1),
                up("Pocket depth", [0, lock_y - nut_r, knob_z], [0, lock_y - nut_r, knob_z + nut_pocket], -1, 1)
            ], section(CUT, [lock_y - knob_r - 1, knob_z - 1, lock_y + knob_r + 1, knob_top + 1])]
        ]],
        ["shoe", "Shoe", 1, [
            "The shoe slides in the base's channel and can't turn there, so the lock bolt can't turn either.",
            "Print the shoe upside down, as Shoe only shows it."
        ], shoe_rgb / 255, [
            ["below", "Underside", BELOW, [
                across("Width", [-Shoe_width / 2, lock_y - Shoe_length / 2, 0], [Shoe_width / 2, lock_y - Shoe_length / 2, 0], -1, 1),
                up("Length", [Shoe_width / 2, lock_y - Shoe_length / 2, 0], [Shoe_width / 2, lock_y + Shoe_length / 2, 0], -1, 1),
                up("Pocket flats", [0, lock_y - flat_r, 0], [0, lock_y + flat_r, 0], 1, 1)
            ]],
            ["section", "A-A / Through the axis", RIGHT, [
                across("Pocket flats", [0, lock_y - flat_r, shoe_z], [0, lock_y + flat_r, shoe_z], -1, 1),
                across("Hole", [0, lock_y - bolt_r, channel_depth], [0, lock_y + bolt_r, channel_depth], 1, 1),
                up("Floor", [0, lock_y - flat_r, channel_depth - Shoe_floor], [0, lock_y - bolt_r, channel_depth], -1, 1),
                up("Height", [0, lock_y + Shoe_length / 2, shoe_z], [0, lock_y + bolt_r, channel_depth], 1, 1)
            ], section(CUT, [lock_y - Shoe_length / 2 - 1, shoe_z - 1, lock_y + Shoe_length / 2 + 1, channel_depth + 1])]
        ]]
    ], bolts ? [
        ["pad", "Pad", 4, [
            "One pad goes under the bench on each bench bolt, between the wood and the nut."
        ], pad_rgb / 255, [
            ["top", "Top", TOP, [
                across("Diameter", [pad_x - Pad_diameter / 2, pad_y, 0], [pad_x + Pad_diameter / 2, pad_y, 0], -1, 1),
                across("Hole", [pad_x - bolt_r, pad_y, 0], [pad_x + bolt_r, pad_y, 0], 1, 1)
            ]],
            ["front", "Front", FRONT, [
                up("Thickness", [pad_x + Pad_diameter / 2, pad_y, pad_z], [pad_x + Pad_diameter / 2, pad_y, pad_z + Pad_thickness], 1, 1)
            ]]
        ]]
    ] : []));
}

module assembly_drawings() echo("DRAWING_V1", ["mm", [
    ["front", "Front / operator's side", FRONT, [
        across("Width", [-sled_half, 0, rest_z], [sled_half, 0, rest_z], -1, 1),
        up("Tool rest height", [-half, 0, 0], [-sled_half, 0, rest_z], -1, 1),
        up("Above the bench", [half, 0, 0], [knob_r, 0, knob_top], 1, 1)
    ]],
    ["top", "Top / wheel end up", TOP, [
        up("Travel", [-half, -sled_length, 0], [-half, end_y, 0], -1, 1),
        up("Lock from end", [sled_half, 0, 0], [knob_r, lock_y, 0], 1, 1),
        across("Width", [-sled_half, -sled_length, 0], [sled_half, -sled_length, 0], -1, 1)
    ]],
    ["right", "Right", RIGHT, [
        across("Base length", [0, end_y, 0], [0, 0, 0], -1, 1),
        across("Sled length", [0, -sled_length, rest_z], [0, 0, rest_z], 1, 1)
    ]],
    ["joint-longitudinal", "A-A / Along the travel, through the lock bolt", RIGHT, [
        across("Shoe", [0, lock_y - Shoe_length / 2, 0], [0, lock_y + Shoe_length / 2, 0], -1, 1),
        up("Sled", [0, lock_y + bolt_r, sled_z], [0, lock_y + bolt_r, rest_z], 1, 1)
    ], section(CUT, [lock_y - knob_r - 4, -1, lock_y + knob_r + 4, knob_top + 1], ["left", "right"], [
        "Turning the knob pulls the shoe up under the lips and the sled down onto the bevels."
    ])],
    ["joint-transverse", "B-B / Across the travel, through the lock bolt", FRONT, [
        across("Between skirts", [-skirt_half, 0, sled_z - Skirt_drop], [skirt_half, 0, sled_z - Skirt_drop], -1, 1),
        up("Bevel", [half - Bevel, 0, base_height], [half, 0, base_height - Bevel], 1, 1),
        up("Tool rest height", [-half, 0, 0], [-sled_half, 0, rest_z], -1, 1)
    ], section(lock_row + CUT, [-sled_half - 1, -1, sled_half + 1, knob_top + 1], [], [
        str("The flat faces stay ", Seat_gap, " mm apart.")
    ], [for (s = [-1, 1]) line([s * (half - Bevel), lock_y, base_height], [s * half, lock_y, base_height - Bevel])])]
], ["Slide and lock", "Sections through the lock bolt, along and across the travel. Hatching distinguishes the base, the sled, the shoe, the knob and the hardware.",
    "The sled rests on the base's two 45-degree bevels."]]);

if (drawing) {
    part_drawings();
    assembly_drawings();
    assembly(0, reference = false);
} else if (View == "assembly") assembly(Explode / 100 * 28);
else if (View == "base") paint(base_rgb) printed(base_length, base_height) base();
else if (View == "sled") paint(sled_rgb) printed(sled_length, Sled_thickness) sled();
else if (View == "knob") paint(knob_rgb) printed(0, Knob_height) knob();
else if (View == "shoe") paint(shoe_rgb) printed(0, 0) shoe();
else paint(pad_rgb) pad();

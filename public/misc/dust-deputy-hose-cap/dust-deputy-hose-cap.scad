// Dust Deputy hose cap for a DeWalt or a RIDGID hose
//
// One printed cap on the inlet of an Oneida Dust Deputy 2.5 Deluxe cyclone
// that locks onto either of two vacuum hoses' ends: the DeWalt StealthSonic
// hose's, whose cantilever clip has an up-pointing barb, or the RIDGID VT2534
// 1-1/4" hose's, whose seesaw lever has a down-pointing hook.
//
// The back end is a sleeve that pushes over the outside of the Dust Deputy's
// inlet tube, which has no lip. Slots turn the sleeve into fingers, and a
// hose clamp in the shallow seat round it squeezes them onto the tube.
//
// The bore is sized for the RIDGID end, the thicker of the two. A seal in a
// groove near the front grips the thinner DeWalt end and seals both. The
// printed seal is a TPU lip seal: a base that fills the groove's outer part,
// and a thin lip slanting in towards the cyclone that bends out of the way of
// either end and presses on it. Solid TPU is far stiffer than an O-ring's
// rubber, and the RIDGID end is about 1 mm wider than the DeWalt's at the
// groove, so a solid ring tight on the DeWalt would make the RIDGID hard to
// push in. The groove also takes an AS568-140 O-ring (56.82 x 2.62 mm).
//
// Latches:
//   DeWalt: a loop at the front on +Y. The clip slides under the loop's bar
//           and its barb springs up behind the bar. The cap's surface is
//           lowered under the clip so the clip can flex.
//   RIDGID: a groove round all but the DeWalt loop. The lever's hook rides up a ramp
//           from the front, climbs a crest at the groove's overhanging edge
//           and snaps down into the groove. Put the lever anywhere but under
//           the DeWalt loop.
//
// The hose ends were measured with calipers, a few sizes estimated from
// photos (marked below). Fit tests settled the rest: a sleeve ring on the
// inlet, then a front ring with both latches and three versions of the
// RIDGID catch side by side. The second version, with the crest 4.6 mm above
// the hose's surface and 1.2 mm of room past the edge, clicked most firmly.
//
// Frame: Z up as printed, the front face (where the hoses go in) on the bed
// at Z=0 and the axis on Z. Print the cap in PETG and the seal in TPU, both
// as modelled, front face down. No downward-facing surface is steeper than
// 40 degrees from vertical, so neither needs supports. The defaults were
// printed on a Bambu Lab A1 with a 0.4 mm nozzle: the cap in PETG with
// 4 walls and 30% infill, the seal in Overture 95A TPU at 225 C, both on a
// textured PEI plate.

/* [View] */
// The cap with its seal in place, or one part on its own as printed, to download and print.
View = "assembly"; // [assembly:Cap with its seal, cap:Cap only (print in PETG), seal:Seal only (print in TPU)]
// How far the seal comes out of the front of its groove, in percent. Zero is in place.
Explode = 0; // [0:1:100]

/* [Dust Deputy inlet] */
// Outside diameter of the Dust Deputy's inlet tube
Inlet_diameter = 64; // [60:0.05:66]
// Added to the inlet's diameter for the sleeve. The hose clamp closes it.
Sleeve_clearance = 0.25; // [0:0.05:1]
// How far the sleeve goes over the inlet. The inlet's straight part is 30.8 mm long.
Sleeve_length = 22; // [18:0.5:30]
// Sleeve wall thickness
Sleeve_wall = 2.4; // [1.6:0.1:4]
// Slots that turn the sleeve into fingers for the clamp to squeeze. Zero leaves it whole.
Slots = 6; // [0:1:12]
// Width of the hose clamp's seat. A 1/2 inch band fits 14.5 mm.
Clamp_width = 14.5; // [8:0.5:16]

/* [Hose ends] */
// Added to the RIDGID end's diameter for the bore
Bore_clearance = 0.3; // [0:0.05:1]
// Height of the RIDGID catch's crest above the hose's surface. The hook stands 2.78 mm above the hose at rest and 4.76 mm with the lever pressed.
Catch_crest = 4.6; // [3.6:0.05:4.75]
// Room for the RIDGID hook past the catch's edge
Catch_room = 1.2; // [0.4:0.05:2]

/* [TPU seal] */
// How far the lip's tip reaches inside the DeWalt end's surface. The RIDGID end is about 1 mm wider there.
Lip_interference = 0.4; // [0:0.05:1]
// Lip slant from the axis. Printed front face down, the lip's underside is this far from vertical.
Lip_angle = 25; // [20:1:40]

/* [Hidden] */
$fn = 180;
Max_overhang = 40;  // steepest downward-facing surface when printed, from vertical
Min_wall = 1.2;     // thinnest wall the checks allow

// DeWalt StealthSonic hose end (the letters are the measurement photos')
dw_tip_od = 56.67;      // A
dw_back_od = 58.18;     // B
dw_back_from_tip = 48;  // where B was taken: estimated from the photos
dw_tip_to_peg = 26.5;   // C: the end's stop, the peg, is at the cap's front face
dw_tip_to_barb = 21.98; // D: tip to the barb's flat back face
dw_clip_gap = 6.35;     // G: gap under the clip just behind the barb (1/4")
dw_barb_h = 2.13;       // H: barb height above the top of the clip
dw_clip_t = 2.66;       // clip thickness near the barb
dw_clip_w = 18.25;      // clip width near the barb
dw_tab_len = 8;         // tab past the barb's back face: from the photos
dw_tab_drop = 0.7;      // tab tip below the clip's underside: from the photos
dw_arm_len = 43;        // post to barb: from the photos

// RIDGID VT2534 hose end
rg_tip_od = 57.37;      // A
rg_back_od = 58.37;     // B: just in front of the step
rg_back_from_tip = 33;  // where B was taken: estimated from the photos
rg_tip_to_stem = 34.10; // C: the end's stop, the stem's step, is at the cap's front face
rg_tip_to_hook = 18.8;  // D: tip to the hook's back face
rg_hook_gap = 2.78;     // H: gap under the hook at rest (7/64")
rg_hook_gap_max = 4.76; // gap under the hook with the lever pressed (3/16")
rg_tooth_len = 5.0;     // estimated from the photos

// Bore
bore_chamfer = 0.3;     // lead-in at the hose entrance
front_len = 25;         // bore length, in front of the Dust Deputy's rim

// Seal groove, sized for an AS568-1xx O-ring's 2.62 mm cord
o_cord = 2.62;
o_dw_squeeze = 0.27;    // how much the DeWalt end squeezes an O-ring
o_z0 = 2.4;             // groove starts this far in from the front face
o_width = 3.2;          // full-depth width; the back wall then slopes in to the bore

// Sleeve
sleeve_chamfer = 0.8;
slot_w = 1.6;
slot_root = 4;          // slots start this far behind the inlet's rim
clamp_depth = 0.5;
clamp_lip = 1.5;        // lip behind the clamp seat, at the open end

// DeWalt loop
dw_side_clear = 0.75;   // each side of the clip, inside the loop
dw_leg_t = 3.0;
dw_leg_y0 = 28.3;       // legs start here: clear of the hose's bore, low enough to merge into the groove floor
dw_bar_t = 3.0;
dw_bar_clear = 0.4;     // between the clip's top and the bar's underside
dw_bar_play = 0.5;      // axial play between the bar and the barb
dw_bar_chamfer = 1.0;   // lead-in under the bar's front edge
relief_front = 32.5;    // cap surface under the clip, over the seal groove
relief_back = 31.5;     // cap surface under the clip's tab, behind the groove
relief_step_z = 6.0;    // where the surface steps down (over 1 mm)

// RIDGID catch
rg_ramp_start_h = 2.0;  // the ramp starts this far above the bore at the front face
rg_ramp_angle = 30;     // ramp from the axis
rg_band_h = 3.55;       // band height before the crest, above the hose's surface
rg_crest_angle = 30;    // crest ramp, from the axis
rg_crest_flat = 1.0;    // flat top of the crest, so the edge isn't a knife edge
rg_undercut = 20;       // the catch face leans back this far, so the edge overhangs the groove
rg_floor_clear = 0.7;   // the groove floor sits this far under the hook's rest, so the hook falls to its own stop
rg_groove_extra = 1.0;  // groove length past the hook's tooth

// TPU seal
seal_lip_t = 0.8;       // lip thickness: with the base, it fills the groove's depth at the front face
seal_front_clear = 0.3; // front inner edge, outside the RIDGID end's surface
seal_base_w = 0.85;     // base thickness, radially: two TPU walls
seal_od_interf = 0.2;   // base OD over the groove bottom, on the diameter, so it stays put
seal_clear = 0.05;      // axial clearance at the groove's front and back walls
explode_travel = 15;    // how far the seal comes out at 100%

// ---------- Derived ----------
t = tan(Max_overhang);
function od_at(tip_od, back_od, back_from_tip, d) = tip_od + (back_od - tip_od) * d / back_from_tip;
// The hose ends' outside diameters at height z in the cap, their stops at z = 0
function dw_od(z) = od_at(dw_tip_od, dw_back_od, dw_back_from_tip, dw_tip_to_peg - z);
function rg_od(z) = od_at(rg_tip_od, rg_back_od, rg_back_from_tip, rg_tip_to_stem - z);
function bore_r(z) = (rg_od(z) + Bore_clearance) / 2;

T = front_len;
r_b0 = bore_r(0);
r_bT = bore_r(T);
r_si = (Inlet_diameter + Sleeve_clearance) / 2;
r_so = r_si + Sleeve_wall;
z_end = T + Sleeve_length;

// RIDGID catch
rg_hook_z = rg_tip_to_stem - rg_tip_to_hook;  // the hook's back face
rg_rh_hook = rg_od(rg_hook_z) / 2;            // the hose's surface under the hook
rg_hook_r = rg_rh_hook + rg_hook_gap;         // the hook's tooth at rest
ramp_r0 = r_b0 + rg_ramp_start_h;
band_r = rg_rh_hook + rg_band_h;
crest_r = rg_rh_hook + Catch_crest;
lip_z = rg_hook_z - Catch_room;               // the catch's edge
relief_end = lip_z + 0.2;                     // the lowered surface under the DeWalt clip runs just past the edge
crest_z1 = lip_z - rg_crest_flat;
crest_z0 = crest_z1 - (crest_r - band_r) / tan(rg_crest_angle);
band_z0 = (band_r - ramp_r0) / tan(rg_ramp_angle);
floor_r = rg_hook_r - rg_floor_clear;
corner_z = lip_z - (crest_r - floor_r) * tan(rg_undercut);
groove_z2 = rg_hook_z + rg_tooth_len + rg_groove_extra;
groove_out_z = groove_z2 + (r_so - floor_r) / t;  // the groove's back wall reaches the sleeve's outside

// DeWalt loop
dw_barb_z = dw_tip_to_peg - dw_tip_to_barb;
dw_rh_barb = dw_od(dw_barb_z) / 2;
dw_arm_under = dw_rh_barb + dw_clip_gap;
bar_under = dw_arm_under + dw_clip_t + dw_bar_clear;
bar_top = bar_under + dw_bar_t;
bar_len = dw_barb_z - dw_bar_play;
in_half = dw_clip_w / 2 + dw_side_clear;
out_half = in_half + dw_leg_t;
dw_engage = dw_arm_under + dw_clip_t + dw_barb_h - bar_under;

// Seal groove
o_zc = o_z0 + o_width / 2;
o_r = dw_od(o_zc) / 2 + o_cord - o_dw_squeeze;  // groove bottom radius
o_z1 = o_z0 + o_width;
o_roof_h = (o_r - bore_r(o_z1)) / t;             // height of the sloping back wall

// Clamp seat
zc1 = z_end - clamp_lip - clamp_depth;
zc0 = zc1 - Clamp_width;

// TPU seal, in the cap's frame
seal_z = o_z0 + seal_clear;                                  // front face
seal_r_front = rg_od(seal_z) / 2 + seal_front_clear;         // lip root, inner edge
seal_r_tip = dw_od(o_zc) / 2 - Lip_interference;
seal_z_tip = seal_z + (seal_r_front - seal_r_tip) / tan(Lip_angle);
seal_w = seal_lip_t / cos(Lip_angle);                        // lip width across each layer
seal_r_out = o_r + seal_od_interf / 2;
seal_r_base = seal_r_out - seal_base_w;
seal_z_root = seal_z + (seal_r_front + seal_w - seal_r_base) / tan(Lip_angle);
seal_z_back = o_z1 - seal_clear + (o_r - seal_r_base) / t;
seal_h = seal_z_back - seal_z;
seal_web = seal_z_root - seal_z;  // solid under the notch between the lip and the base

// Walls
wall_over_clamp = Sleeve_wall - clamp_depth;
// Across the RIDGID groove's sloping back wall from the inside corner of the sleeve, at the inlet's rim
wall_at_rim = (floor_r + (T - groove_z2) * t - r_si) * cos(Max_overhang);

assert(crest_r < rg_hook_r + (rg_hook_gap_max - rg_hook_gap), "The RIDGID crest must be lower than the hook lifts with the lever pressed.");
assert(Catch_crest > rg_band_h, "The RIDGID crest must stand above the band in front of it.");
assert(wall_over_clamp >= Min_wall, "The clamp seat must leave a wall under it.");
assert(wall_at_rim >= Min_wall, "The RIDGID groove must leave a wall over the inside of the sleeve.");
assert(zc0 >= groove_out_z, "The clamp seat must stay behind the RIDGID groove.");
assert(seal_web >= 0.05, "The seal's lip must join its base above the front face.");

// ---------- Cap ----------
module body_profile() {
    polygon([
        [r_b0 + bore_chamfer, 0],
        [ramp_r0, 0],
        [band_r, band_z0],
        [band_r, crest_z0],
        [crest_r, crest_z1],
        [crest_r, lip_z],
        [floor_r, corner_z],
        [floor_r, groove_z2],
        [r_so, groove_out_z],
        [r_so, zc0],
        [r_so - clamp_depth, zc0],
        [r_so - clamp_depth, zc1],
        [r_so, zc1 + clamp_depth / t],
        [r_so, z_end],
        [r_si + sleeve_chamfer, z_end],
        [r_si, z_end - sleeve_chamfer],
        [r_si, T],
        [r_bT, T],
        [r_b0, bore_chamfer / t]
    ]);
}

module seal_groove() {
    rotate_extrude() polygon([
        [bore_r(o_z0) - 1, o_z0],
        [o_r, o_z0],
        [o_r, o_z1],
        [bore_r(o_z1) - 1, o_z1 + o_roof_h + 1 / t]
    ]);
}

// Lowers the cap's surface between the loop's legs, under the clip.
module clip_relief() {
    intersection() {
        rotate_extrude() polygon([
            [relief_front, -1],
            [bar_under - 0.2, -1],
            [bar_under - 0.2, relief_end],
            [relief_back, relief_end],
            [relief_back, relief_step_z + 1],
            [relief_front, relief_step_z]
        ]);
        translate([-in_half, 0, -2]) cube([2 * in_half, 50, relief_end + 2.2]);
    }
}

module loop() {
    for (s = [-1, 1])
        translate([s > 0 ? in_half : -out_half, dw_leg_y0, 0])
            cube([dw_leg_t, bar_top - dw_leg_y0, T + 2]);
    translate([-out_half, bar_under, 0]) cube([2 * out_half, dw_bar_t, bar_len]);
}

module slots() {
    if (Slots > 0) for (i = [0 : Slots - 1])
        rotate([0, 0, 90 + 180 / Slots + i * 360 / Slots])
            translate([r_si - 1, -slot_w / 2, T + slot_root]) cube([r_so - r_si + 2, slot_w, Sleeve_length]);
}

module cap() {
    difference() {
        union() {
            rotate_extrude() body_profile();
            loop();
        }
        clip_relief();
        // Lead-in under the bar's front edge for the clip
        translate([-in_half, 0, 0]) rotate([90, 0, 90]) linear_extrude(2 * in_half) polygon([
            [bar_under - 1, -1], [bar_under + dw_bar_chamfer, -1], [bar_under + dw_bar_chamfer, 0],
            [bar_under, dw_bar_chamfer / t], [bar_under - 1, dw_bar_chamfer / t]]);
        seal_groove();
        slots();
        // The legs reach 2 mm behind the inlet's rim, into the groove's back wall; keep them out of the sleeve.
        translate([0, 0, T]) cylinder(r = r_si, h = Sleeve_length + 1);
    }
}

// ---------- TPU seal ----------
module seal_profile() {
    polygon([
        [seal_r_front, seal_z],
        [seal_r_out, seal_z],
        [seal_r_out, o_z1 - seal_clear],
        [o_r, o_z1 - seal_clear],
        [seal_r_base, seal_z_back],
        [seal_r_base, seal_z_root],
        [seal_r_tip + seal_w, seal_z_tip],
        [seal_r_tip, seal_z_tip]
    ]);
}
module seal() { rotate_extrude() seal_profile(); }

function mm(x) = round(x * 100) / 100;
echo(str("Bore: ", mm(2 * r_b0), " mm across at the front face, narrowing to ", mm(2 * r_bT), " mm at the inlet's rim, ", mm(T), " mm in"));
echo(str("Sleeve: ", mm(2 * r_si), " mm inside, ", mm(2 * r_so), " mm outside, ", mm(Sleeve_length), " mm over the inlet; ",
    Slots, Slots == 1 ? " slot" : " slots", "; clamp seat ", mm(Clamp_width), " mm wide, ", mm(zc0), " to ", mm(zc1), " mm from the front"));
echo(str("Seal groove: ", mm(o_z0), " to ", mm(o_z1), " mm from the front, ", mm(2 * o_r), " mm across at the bottom"));
echo(str("TPU seal: ", mm(2 * seal_r_out), " mm outside, ", mm(2 * seal_r_front), " mm inside at the front, lip tip ",
    mm(2 * seal_r_tip), " mm across, ", mm(seal_h), " mm tall"));
echo(str("DeWalt loop: bar ", mm(2 * out_half), " mm wide, underside ", mm(bar_under), " mm from the axis, ", mm(bar_len),
    " mm long; the barb rises ", mm(dw_engage), " mm behind it"));
echo(str("RIDGID catch: crest ", mm(2 * crest_r), " mm across, edge at ", mm(lip_z), " mm from the front; groove floor ",
    mm(2 * floor_r), " mm across, to ", mm(groove_z2), " mm"));
echo(str("Overall: ", mm(2 * r_so), " mm across the sleeve, ", mm(z_end), " mm long"));
echo(str("DeWalt hose end: ", dw_tip_od, " mm across at the tip, ", dw_back_od, " mm at ", dw_back_from_tip, " mm back; the peg stops it ",
    dw_tip_to_peg, " mm from the tip; the barb's back face is ", dw_tip_to_barb, " mm from the tip, ", dw_clip_gap, " mm over the hose"));
echo(str("RIDGID hose end: ", rg_tip_od, " mm across at the tip, ", rg_back_od, " mm at ", rg_back_from_tip, " mm back; the stem's step stops it ",
    rg_tip_to_stem, " mm from the tip; the hook's back face is ", rg_tip_to_hook, " mm from the tip, ", rg_hook_gap, " mm over the hose (",
    rg_hook_gap_max, " mm with the lever pressed)"));

CAP = [29, 158, 117] / 255;  // #1d9e75
SEAL = [83, 74, 183] / 255;  // #534ab7

// ---------------------------------------------------------------------------
// Dimensioned drawings, for the site's private $misc_drawing pass. This pass
// draws the cap and the seal in place, whatever the View, at 24 facets round
// rather than 180: the views draw every facet's edge, and 180 would turn
// each curved face into a smear of lines.
FRONT = [[1, 0, 0], [0, 0, 1], [0, -1, 0]];  // from -Y, the DeWalt loop behind
TOP = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];     // looking down on the sleeve's end
RIGHT = [[0, 1, 0], [0, 0, 1], [1, 0, 0]];   // from +X, the loop on the right
// The sections cut this far off the axis, so the plane misses the facets'
// shared edges, which lie on it at 90 and 270 degrees round.
CUT = 0.05;

// Witnesses as [whole mm, millionths], so they survive echo's six significant digits.
function dp(p) = [for (n = p) [floor(n), round((n - floor(n)) * 1000000)]];
function dim(label, a, b, direction, side, tier = 1) = [label, dp(a), dp(b), direction, side, tier];
function section(crop, breaks = []) = [dp([CUT, 0, 0])[0], [for (n = crop) dp([n, 0, 0])[0]], breaks, [], []];

if (!is_undef($misc_drawing) && $misc_drawing) {
    echo("PART_DRAWINGS_V1", [
        ["cap", "Cap", 1, [
            "Print front face down in PETG, without supports: no downward-facing face is past 40 degrees from vertical.",
            str("RIDGID catch: ramp and crest ", rg_ramp_angle, " degrees from the axis; the catch's edge undercuts ", rg_undercut, " degrees."),
            "The catch runs round all but the DeWalt loop, whose legs and bar stand on +Y.",
            "The seal groove takes the TPU seal or an AS568-140 O-ring (56.82 x 2.62 mm).",
            "A hose clamp in the seat squeezes the sleeve's fingers onto the Dust Deputy's inlet."
        ], CAP, [
            ["section", "A-A / Section through the axis and the DeWalt loop", RIGHT, [
                dim("Catch edge", [0, -crest_r, 0], [0, -crest_r, lip_z], "vertical", -1, 1),
                dim("Groove end", [0, -floor_r, 0], [0, -floor_r, groove_z2], "vertical", -1, 2),
                dim("Bore", [0, -r_b0, 0], [0, -r_bT, T], "vertical", -1, 3),
                dim("Overall", [0, -r_so, 0], [0, -r_so, z_end], "vertical", -1, 4),
                dim("Bar", [0, bar_top, 0], [0, bar_top, bar_len], "vertical", 1, 1),
                dim("Clamp seat", [0, r_so - clamp_depth, zc0], [0, r_so - clamp_depth, zc1], "vertical", 1, 1),
                dim("Bore at front", [0, -r_b0, 0], [0, r_b0, 0], "horizontal", -1, 1),
                dim("Bore at rim", [0, -r_bT, T], [0, r_bT, T], "horizontal", -1, 2),
                dim("Seal groove", [0, -o_r, o_z0], [0, o_r, o_z0], "horizontal", -1, 3),
                dim("Sleeve", [0, -r_so, z_end], [0, r_so, z_end], "horizontal", -1, 4),
                dim("Sleeve inside", [0, -r_si, z_end - sleeve_chamfer], [0, r_si, z_end - sleeve_chamfer], "horizontal", 1, 1)
            ], section([-r_so - 1, -1, bar_top + 1, z_end + 1])],
            ["catch", "B / RIDGID catch", RIGHT, [
                dim("Crest", [0, -crest_r, crest_z0], [0, -crest_r, lip_z], "vertical", -1, 1),
                dim("Groove", [0, -crest_r, lip_z], [0, -floor_r, groove_z2], "vertical", -1, 2),
                dim("Lift", [0, -band_r, crest_z0], [0, -crest_r, crest_z1], "horizontal", -1, 1),
                dim("Step", [0, -crest_r, lip_z], [0, -floor_r, corner_z], "horizontal", 1, 1)
            ], section([-crest_r - 1, crest_z0 - 2, -bore_r(T) + 1, groove_z2 + 2], ["top", "bottom"])],
            ["loop", "C / DeWalt loop and seal groove", RIGHT, [
                dim("Groove start", [0, bore_r(o_z0), 0], [0, bore_r(o_z0), o_z0], "vertical", -1, 1),
                dim("Seal groove", [0, bore_r(o_z0), o_z0], [0, o_r, o_z1], "vertical", -1, 2),
                dim("Bar", [0, bar_top, 0], [0, bar_top, bar_len], "vertical", 1, 1),
                dim("Clip room", [0, relief_front, 0], [0, bar_under, 0], "horizontal", -1, 1),
                dim("Bar", [0, bar_under, 0], [0, bar_top, 0], "horizontal", -1, 2),
                dim("Groove depth", [0, bore_r(o_z1), o_z1], [0, o_r, o_z1], "horizontal", 1, 1)
            ], section([r_b0 - 1.5, -1, bar_top + 1, relief_end + 1.5], ["top"])]
        ]],
        ["seal", "TPU seal", 1, [
            "Print front face down in TPU without supports; the defaults were Overture 95A at 225 °C.",
            str("The lip slants ", Lip_angle, " degrees from the axis, towards the cyclone, and is ", seal_lip_t, " mm thick."),
            "Fit it with its flat face towards the cap's front face."
        ], SEAL, [
            ["section", "A-A / Section through the axis", FRONT, [
                dim("Outside", [-seal_r_out, 0, seal_z], [seal_r_out, 0, seal_z], "horizontal", -1, 1),
                dim("Front inside", [-seal_r_front, 0, seal_z], [seal_r_front, 0, seal_z], "horizontal", -1, 2),
                dim("Lip tip", [-seal_r_tip, 0, seal_z_tip], [seal_r_tip, 0, seal_z_tip], "horizontal", 1, 1),
                dim("Height", [seal_r_out, 0, seal_z], [seal_r_base, 0, seal_z_back], "vertical", 1, 1)
            ], section([-seal_r_out - 1, seal_z - 1, seal_r_out + 1, seal_z_back + 1])],
            ["profile", "B / Profile", FRONT, [
                dim("Lip tip", [seal_r_tip, 0, seal_z], [seal_r_tip, 0, seal_z_tip], "vertical", -1, 1),
                dim("Base", [seal_r_out, 0, seal_z], [seal_r_out, 0, o_z1 - seal_clear], "vertical", 1, 1),
                dim("Height", [seal_r_out, 0, seal_z], [seal_r_base, 0, seal_z_back], "vertical", 1, 2),
                dim("Front face", [seal_r_front, 0, seal_z], [seal_r_out, 0, seal_z], "horizontal", -1, 1),
                dim("Base", [seal_r_base, 0, seal_z_back], [seal_r_out, 0, seal_z_back], "horizontal", 1, 1),
                dim("Lip", [seal_r_tip, 0, seal_z_tip], [seal_r_front, 0, seal_z], "horizontal", 1, 2)
            ], section([seal_r_tip - 0.5, seal_z - 0.5, seal_r_out + 0.5, seal_z_back + 0.5])]
        ]]
    ]);
    echo("DRAWING_V1", ["mm", [
        ["front", "Front", FRONT, [
            dim("Overall", [r_so, 0, 0], [r_so, 0, z_end], "vertical", 1, 1),
            dim("Catch edge", [-crest_r, 0, 0], [-crest_r, 0, lip_z], "vertical", -1, 1),
            dim("Crest", [-crest_r, 0, lip_z], [crest_r, 0, lip_z], "horizontal", -1, 1),
            dim("Sleeve", [-r_so, 0, z_end], [r_so, 0, z_end], "horizontal", 1, 1)
        ]],
        ["top", "Top / sleeve end", TOP, [
            dim("Overall", [0, -r_so, z_end], [0, bar_top, 0], "vertical", 1, 1),
            dim("Bar", [-out_half, bar_top, 0], [out_half, bar_top, 0], "horizontal", 1, 1)
        ]],
        ["right", "Right / DeWalt loop", RIGHT, [
            dim("Bar", [0, bar_top, 0], [0, bar_top, bar_len], "vertical", 1, 1),
            dim("Loop", [0, bar_top, 0], [0, bar_top, T + 2], "vertical", 1, 2)
        ]]
    ]]);
    color(CAP) cap($fn = 24);
    color(SEAL) seal($fn = 24);
} else if (View == "cap") color(CAP) cap();
else if (View == "seal") color(SEAL) translate([0, 0, -seal_z]) seal();
else {
    color(CAP) cap();
    color(SEAL) translate([0, 0, -Explode / 100 * explode_travel]) seal();
}

// AirLock plug for a RIDGID 1-1/4 inch hose's stock end
//
// A RIDGID 1-1/4" vacuum hose (VT2534) takes its stock end or a DeWalt
// DWV9000 AirLock connector on the same left-hand thread. This plug screws
// into the stock end in place of the hose and gives the stock end a male
// AirLock port, so the DWV9000 can stay on the hose and the stock end clicks
// on and off it. The DWV9000 pushes onto the port and its collar turns to
// lock into the groove, so locking it never twists the threaded joints.
//
// Frame: Z up as printed, the AirLock tip on the bed at Z=0 and the axis on
// Z. Print it as modelled. No downward-facing surface is steeper than
// 40 degrees from vertical, so it needs no supports. The defaults were
// printed in PETG on a Bambu Lab A1 with a 0.4 mm nozzle, 4 walls and 30%
// infill, and fit both the hose's stock end and a DWV9000.
//
// The AirLock port follows a STEP model of a DeWalt AirLock port. Its
// spigot diameter was fit-tested on test stubs of 42.5, 42.75 and 43 mm,
// and the DWV9000 fit best on 42.5 mm, the STEP's own size.
//
// The thread is a male copy of the hose's own thread. Its profile was
// measured from the bore of a 3D model of RIDGID's 1-1/4" camlock adapter
// ring, which screws onto the hose: left-hand, 5.461 mm pitch, about 42.7 mm
// across the ring's thread roots. THREAD, under [Hidden], is that bore's
// profile, made symmetric and limited to 39 degrees from vertical on its
// downward-facing flank. Thread_clearance comes off it all round. Test
// stubs at 0.25, 0.5 and 0.75 mm clearance screwed into the stock end best
// at 0.75 mm.

/* [AirLock port] */
// Diameter of the spigot the DWV9000 pushes onto
Spigot_diameter = 42.5; // [42:0.05:43.5]
// Diameter of the bore through the port
Port_bore = 34.9; // [30:0.1:36]

/* [Hose thread] */
// Radial clearance from the stock end's thread, all round
Thread_clearance = 0.75; // [0:0.05:1.5]
// Length of the thread, in turns of its 5.461 mm pitch
Thread_turns = 4; // [2:0.25:8]
// Diameter of the bore through the thread, narrower than the port's for a thicker wall under the thread
Thread_bore = 32; // [26:0.1:35]

/* [Hidden] */
Max_overhang = 40;    // steepest downward-facing surface, degrees from vertical
Min_wall = 1.5;       // thinnest wall the checks allow
Steps = 120;          // angular samples round the thread (the printed file had 360; this is within 0.01 mm)
Row = 0.1;            // height between rows of samples up the thread

// AirLock port, from the STEP: Z from the tip
Tip_chamfer = 0.4;    // radial lead-in at the tip, at Max_overhang
Groove_start = 15.3;  // the locking groove's front flank starts
Groove_floor_d = 38.9;
Flank_slope = 1.8 / 1.4;  // front flank, radial over axial (52 degrees from the axis)
Groove_end = 20.4;    // the groove floor ends; the back flank rises at Max_overhang
Seat = 32;            // the seat cone starts here; the DWV9000 stops on it
Flange_d = 46.5;
Flange_top = 38;      // the stock end screws down onto this face
Bore_step = 34;       // the bore narrows here, at Max_overhang

// Hose thread
Pitch = 5.461;
Lead_in = 45;         // the cone that trims the thread's top end, degrees from vertical
Lead_in_inset = 0.3;  // the cone meets the top face this far inside the thread root

// The thread profile at zero clearance, one pitch as [u, radius]: u along
// the axis from the thread's start, radius in mm. Within 0.01 mm of the
// measured profile.
THREAD = [
    [0.0000, 19.4719], [0.0950, 19.4181], [0.1800, 19.3913], [0.2300, 19.3856],
    [0.3201, 19.3869], [0.3651, 19.3964], [0.5001, 19.4548], [2.8155, 21.3271],
    [2.8505, 21.3319], [2.9505, 21.3202], [3.0856, 21.2906], [3.3156, 21.2092],
    [3.4956, 21.1157], [3.7257, 20.9371], [3.9957, 20.6448], [4.0857, 20.5187],
    [4.1358, 20.4709], [4.1808, 20.3936], [4.2258, 20.3398], [4.2708, 20.3178],
    [4.3608, 20.1694], [4.4508, 20.0704], [4.5008, 19.9942], [4.5908, 19.8940],
    [4.7259, 19.6969], [4.7709, 19.6674], [4.8159, 19.6197], [4.8659, 19.5250],
    [4.9509, 19.4581], [5.0009, 19.4305], [5.0909, 19.3964], [5.1359, 19.3869],
    [5.2260, 19.3856], [5.2760, 19.3913], [5.3610, 19.4181], [5.4610, 19.4719]
];

// Derived sizes
t = tan(Max_overhang);
spigot_r = Spigot_diameter / 2;
groove_r = Groove_floor_d / 2;
flange_r = Flange_d / 2;
port_r = Port_bore / 2;
thread_bore_r = Thread_bore / 2;
thread_length = Thread_turns * Pitch;
top = Flange_top + thread_length;
crest_r = max([for (p = THREAD) p[1]]) - Thread_clearance;
root_r = min([for (p = THREAD) p[1]]) - Thread_clearance;
lead_r = root_r - Lead_in_inset;
floor_start = Groove_start + (spigot_r - groove_r) / Flank_slope;  // the front flank reaches the floor
back_top = Groove_end + (spigot_r - groove_r) / t;                 // the back flank reaches the spigot
seat_top = Seat + (flange_r - spigot_r) / t;
lead_height = crest_r - lead_r;  // the lead-in cone trims this much of the thread's top
bore_step_top = Bore_step + (port_r - thread_bore_r) / t;
groove_wall = groove_r - port_r;
thread_wall = lead_r - thread_bore_r;  // thinnest at the top end, where the lead-in cuts inside the roots

assert(spigot_r > groove_r, "The spigot must be wider than the groove floor.");
assert(groove_wall >= Min_wall, "The port bore must leave a wall under the groove.");
assert(thread_wall >= Min_wall, "The thread bore must leave a wall under the thread and its lead-in.");
assert(Thread_bore <= Port_bore, "The thread bore can't be wider than the port bore.");
assert(flange_r > spigot_r, "The flange must be wider than the spigot.");

// The male thread's radius at u along the thread, u = 0 at its start.
function thread_r(u) = lookup(u - Pitch * floor(u / Pitch), THREAD) - Thread_clearance;

// The outside, bottom to top, as [z, radius] for the round AirLock end and
// [z, [radius at each angle]] for the threaded rows. Angles count
// anticlockwise from +X seen from above, and a crest drops as the angle
// grows, which makes the thread left-hand. The bore's rows are [z, radius].
function port_rows() = [
    [0, spigot_r - Tip_chamfer], [Tip_chamfer / t, spigot_r], [Groove_start, spigot_r],
    [floor_start, groove_r], [Groove_end, groove_r], [back_top, spigot_r], [Seat, spigot_r],
    [seat_top, flange_r], [Flange_top, flange_r]
];
function thread_rows() = let(
    count = floor(thread_length / Row + 1e-9),
    zs = [for (k = [0:count]) Flange_top + k * Row, if (count * Row < thread_length - 1e-9) top]
) [for (z = zs) [z, [for (j = [0:Steps - 1])
    min(thread_r(z - Flange_top + j * Pitch / Steps), lead_r + (top - z) * tan(Lead_in))]]];
function bore_rows() = [[0, port_r], [Bore_step, port_r], [bore_step_top, thread_bore_r], [top, thread_bore_r]];

function ring(z, r) = [for (j = [0:Steps - 1]) let(a = 360 * j / Steps, rj = is_list(r) ? r[j] : r) [rj * cos(a), rj * sin(a), z]];
// Index of the point at angle step j in row k, rows counted from `first`.
function at(first, k, j) = (first + k) * Steps + (j % Steps);

// One closed surface: the outside rows, the bore rows and flat caps. The
// rows are worked out here, not at the top level, so the page's quick
// assertion checks don't have to sample the thread.
module plug() {
    outer = concat(port_rows(), thread_rows());
    bore = bore_rows();
    no = len(outer);
    ni = len(bore);
    n = Steps;
    points = [for (row = concat(outer, bore)) each ring(row[0], row[1])];
    faces = [
        for (k = [0:no - 2], j = [0:n - 1]) each [[at(0, k, j), at(0, k + 1, j + 1), at(0, k, j + 1)], [at(0, k, j), at(0, k + 1, j), at(0, k + 1, j + 1)]],
        for (k = [0:ni - 2], j = [0:n - 1]) each [[at(no, k, j), at(no, k, j + 1), at(no, k + 1, j + 1)], [at(no, k, j), at(no, k + 1, j + 1), at(no, k + 1, j)]],
        for (j = [0:n - 1]) each [[at(0, 0, j), at(no, 0, j + 1), at(no, 0, j)], [at(0, 0, j), at(0, 0, j + 1), at(no, 0, j + 1)]],
        for (j = [0:n - 1]) each [[at(0, no - 1, j), at(no, ni - 1, j + 1), at(0, no - 1, j + 1)], [at(0, no - 1, j), at(no, ni - 1, j), at(no, ni - 1, j + 1)]]
    ];
    polyhedron(points, faces, convexity = 10);
}

function mm(x) = round(x * 100) / 100;
echo(str("AirLock port: spigot ", mm(Spigot_diameter), " mm across, bore ", mm(Port_bore), " mm"));
echo(str("Locking groove: floor ", mm(Groove_floor_d), " mm across; front flank from ", mm(Groove_start), " to ",
    mm(floor_start), " mm from the tip, floor to ", mm(Groove_end), " mm"));
echo(str("Seat: the DWV9000 stops at ", mm(Seat), " mm from the tip; flange ", mm(Flange_d), " mm across, top face at ", mm(Flange_top), " mm"));
echo(str("Hose thread: left-hand, ", Pitch, " mm pitch, ", mm(thread_length), " mm long (", Thread_turns, " turns)"));
echo(str("Thread crests ", mm(2 * crest_r), " mm and roots ", mm(2 * root_r), " mm across, ", mm(Thread_clearance),
    " mm inside the stock end's thread; bore ", mm(Thread_bore), " mm"));
echo(str("Overall length ", mm(top), " mm"));

// ---------------------------------------------------------------------------
// Dimensioned drawings, for the site's private $misc_drawing pass. Drawn as
// itself, the plug's thread would show its crests and roots as helical
// creases, broken into steps by the mesh's rows, so this pass draws the
// thread as drawings usually do, with two bodies instead of the plug. The
// outside is the plug turned round its axis with the thread drawn as its
// crest cylinder, for the outside views. Inside it, two thin slices at 0 and
// 180 degrees carry the thread's true profile at those angles, half a pitch
// apart as on the part; the part sheet's sections cut only those slices.
// The slices' outline is moved 0.01 mm into the material, off the tip, the
// flange top and the top, so the outside body hides them in the outside views.
FACETS = Steps;  // round the outside body, as round the plug; the slices share its vertices
INSET = 0.01;
OUTSIDE = [0.125, 0.5, 0.375];
SLICES = [0.25, 0.625, 0.5];
FRONT = [[1, 0, 0], [0, 0, 1], [0, -1, 0]];  // looking at the front, from -Y
TOP = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];     // looking down
RIGHT = [[0, 1, 0], [0, 0, 1], [1, 0, 0]];   // from +X
// The sections cut this far in front of the axis. The plane crosses each
// facet's diagonal near the slices' middle vertices, leaving a cut segment
// about 5% of the outline's segment there; the site drops a cut segment
// whose ends round to the same 0.0001 mm and welds ends 0.0001 mm apart,
// so one between those sizes would leave the contour open. At 0.05 mm, and
// with no thread outline segment shorter than 0.02 mm (thread_outline drops
// closer points), every cut segment is long enough to keep. The port and
// bore outlines have no short segments, only a zero-length one where the
// bores are equal, which the section skips.
CUT = 0.05;
MIN_STEP = 0.02;

// Witnesses as [whole mm, millionths], so they survive echo's six significant digits.
function dp(p) = [for (n = p) [floor(n), round((n - floor(n)) * 1000000)]];
function dim(label, a, b, direction, side, tier = 1) = [label, dp(a), dp(b), direction, side, tier];
function guide(a, b) = [dp(a), dp(b)];
function section(crop, breaks = []) = [dp([CUT, 0, 0])[0], [for (n = crop) dp([n, 0, 0])[0]], breaks, [], []];

// The outline as [radius, z]: up the outside from the tip, then down the bore.
function bore_outline() = [for (k = [len(bore_rows()) - 1:-1:0]) [bore_rows()[k][1], bore_rows()[k][0]]];
function port_outline() = [for (p = port_rows()) [p[1], p[0]]];
// The thread at `phase` along it: its table's points, then every 0.05 mm
// where the lead-in cone trims it. A point within MIN_STEP of the one before
// is dropped, such as where one pitch's last table point meets the next's
// first, and so is one within 0.05 mm of the top, which the slices' top
// moves down 0.01 mm.
function thread_outline(phase) = let(
    trim = top - lead_height - 0.05,
    points = [for (k = [0:ceil(Thread_turns) + 1], p = THREAD) let(z = Flange_top - phase + k * Pitch + p[0]) if (z > Flange_top && z < trim) z],
    zs = concat([Flange_top], points, [for (z = [trim:0.05:top]) z]),
    kept = concat([Flange_top], [for (i = [1:len(zs) - 1]) if (zs[i] - zs[i - 1] >= MIN_STEP && top - zs[i] >= 0.05) zs[i]], [top])
) [for (z = kept) [min(thread_r(z - Flange_top + phase), lead_r + (top - z) * tan(Lead_in)), z]];

// A wedge round the +X axis, 720 / FACETS degrees wide, its sides through
// the outside body's vertices.
module wedge() {
    a = 360 / FACETS;
    translate([0, 0, -1]) linear_extrude(top + 2) polygon([[0, 0], 100 * [cos(a), -sin(a)], 100 * [cos(a), sin(a)]]);
}

// An outline moved `dr` outward, and down off the flange top and the top or
// up off the tip.
function inset(outline, dr) = [for (p = outline)
    [p[0] + dr, p[1] == Flange_top ? Flange_top - INSET : min(max(p[1], INSET), top - INSET)]];

module drawing_bodies() {
    color(OUTSIDE) rotate_extrude($fn = FACETS) polygon(concat(port_outline(),
        [[crest_r, Flange_top], [crest_r, top - lead_height], [lead_r, top]], bore_outline()));
    // The engine can't revolve this outline part way round, so each slice is
    // a full revolution cut down to a wedge.
    color(SLICES) for (a = [0, 180]) rotate([0, 0, a]) intersection() {
        rotate_extrude($fn = FACETS) polygon(concat(
            inset(concat(port_outline(), thread_outline(a / 360 * Pitch)), -INSET), inset(bore_outline(), INSET)));
        wedge();
    }
}

// One pitch of thread on the right of the section, crest to crest: the
// whole pitch nearest the thread's middle, clear of the lead-in.
crest_u = THREAD[search(max([for (p = THREAD) p[1]]), [for (p = THREAD) p[1]])[0]][0];
detail_pitch = max(0, floor((thread_length - lead_height - crest_u - Pitch) / Pitch / 2));
detail_base = Flange_top + detail_pitch * Pitch;
detail_crest = detail_base + crest_u;
flank_start = THREAD[6][0];  // the straight flank, 39 degrees from vertical, runs from here
flank_end = THREAD[7][0];    // to here, just under the crest

if (!is_undef($misc_drawing) && $misc_drawing) {
    echo("PART_DRAWINGS_V1", [["plug", "AirLock plug", 1, [
        str("Hose thread: left-hand, ", Pitch, " mm pitch, crests ", mm(2 * crest_r), " mm and roots ", mm(2 * root_r), " mm across."),
        str("The thread is ", Thread_clearance, " mm inside the profile measured from the bore of RIDGID's 1-1/4\" camlock adapter ring (THREAD in the source)."),
        "Sections through the axis: the right half at 0 degrees, the left at 180, so the left half's teeth sit half a pitch from the right's.",
        str("AirLock groove: the front flank is ", round(atan(Flank_slope)), " degrees from the axis. Every downward-facing face, tip down as printed, is within ", Max_overhang, " degrees of vertical."),
        "Print tip down, without supports. The defaults were printed in PETG with 4 walls and 30% infill."
    ], SLICES, [
        ["section", "A-A / Section through the axis", FRONT, [
            dim("Groove", [-spigot_r, 0, 0], [-spigot_r, 0, Groove_start], "vertical", -1, 1),
            dim("Floor end", [-spigot_r, 0, 0], [-groove_r, 0, Groove_end], "vertical", -1, 2),
            dim("Seat", [-spigot_r, 0, 0], [-spigot_r, 0, Seat], "vertical", -1, 3),
            dim("Flange top", [-spigot_r, 0, 0], [-flange_r, 0, Flange_top], "vertical", -1, 4),
            dim("Thread", [crest_r, 0, Flange_top], [lead_r, 0, top], "vertical", 1, 1),
            dim("Bore step", [port_r, 0, 0], [port_r, 0, Bore_step], "vertical", 1, 2),
            dim("Overall", [spigot_r, 0, 0], [lead_r, 0, top], "vertical", 1, 3),
            dim("Spigot", [-spigot_r, 0, Groove_start], [spigot_r, 0, Groove_start], "horizontal", -1, 1),
            dim("Groove floor", [-groove_r, 0, Groove_end], [groove_r, 0, Groove_end], "horizontal", -1, 2),
            dim("Port bore", [-port_r, 0, 0], [port_r, 0, 0], "horizontal", -1, 3),
            dim("Thread bore", [-thread_bore_r, 0, top], [thread_bore_r, 0, top], "horizontal", -1, 4),
            dim("Thread crests", [-crest_r, 0, top - lead_height], [crest_r, 0, top - lead_height], "horizontal", 1, 1)
        ], section([-flange_r - 1, -1, flange_r + 1, top + 1])],
        ["groove", "B / AirLock locking groove", FRONT, [
            dim("Front flank", [spigot_r, 0, Groove_start], [groove_r, 0, floor_start], "vertical", 1, 1),
            dim("Floor", [groove_r, 0, floor_start], [groove_r, 0, Groove_end], "vertical", 1, 2),
            dim("Back flank", [groove_r, 0, Groove_end], [spigot_r, 0, back_top], "vertical", 1, 3),
            dim("Groove depth", [groove_r, 0, Groove_end], [spigot_r, 0, back_top], "horizontal", 1, 1)
        ], section([port_r - 1, Groove_start - 2.5, spigot_r + 1, back_top + 2.5], ["top", "bottom"])],
        ["thread", "C / One pitch of hose thread", FRONT, [
            dim("Pitch", [crest_r, 0, detail_crest], [crest_r, 0, detail_crest + Pitch], "vertical", 1, 2),
            dim("39° flank", [thread_r(flank_start), 0, detail_base + Pitch + flank_start],
                [thread_r(flank_end), 0, detail_base + Pitch + flank_end], "vertical", 1, 1),
            dim("Thread depth", [root_r, 0, detail_crest + Pitch / 2], [crest_r, 0, detail_crest], "horizontal", 1, 1)
        ], section([thread_bore_r - 1, detail_crest - 1, crest_r + 1, detail_crest + Pitch + 0.5], ["top", "bottom"])]
    ]]]);
    echo("DRAWING_V1", ["mm", [
        ["front", "Front", FRONT, [
            dim("Overall", [spigot_r, 0, 0], [lead_r, 0, top], "vertical", 1, 1),
            dim("Flange top", [-spigot_r, 0, 0], [-flange_r, 0, Flange_top], "vertical", -1, 1),
            dim("Flange", [-flange_r, 0, Flange_top], [flange_r, 0, Flange_top], "horizontal", -1, 1),
            dim("Thread crests", [-crest_r, 0, top - lead_height], [crest_r, 0, top - lead_height], "horizontal", 1, 1)
        ]],
        ["top", "Top / thread end", TOP, [
            dim("Thread bore", [-thread_bore_r, 0, top], [thread_bore_r, 0, top], "horizontal", 1, 1)
        ]],
        ["right", "Right / roots dashed", RIGHT, [
            dim("Thread roots", [0, -root_r, top - lead_height], [0, root_r, top - lead_height], "horizontal", 1, 1)
        ], [], [
            guide([0, -root_r, Flange_top], [0, -root_r, top - lead_height]),
            guide([0, root_r, Flange_top], [0, root_r, top - lead_height])
        ]]
    ]]);
    drawing_bodies();
} else color("#1d9e75") plug();

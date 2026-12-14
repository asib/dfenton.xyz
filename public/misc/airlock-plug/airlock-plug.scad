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
// across the ring's thread roots. The table at the end is that bore's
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
Thread_turns = 4; // [1:0.25:8]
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
seat_top = Seat + (flange_r - spigot_r) / t;
bore_step_top = Bore_step + (port_r - thread_bore_r) / t;
groove_wall = groove_r - port_r;
thread_wall = root_r - thread_bore_r;

assert(spigot_r > groove_r, "The spigot must be wider than the groove floor.");
assert(groove_wall >= Min_wall, "The port bore must leave a wall under the groove.");
assert(thread_wall >= Min_wall, "The thread bore must leave a wall under the thread.");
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
    [Groove_start + (spigot_r - groove_r) / Flank_slope, groove_r], [Groove_end, groove_r],
    [Groove_end + (spigot_r - groove_r) / t, spigot_r], [Seat, spigot_r],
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
    mm(Groove_start + (spigot_r - groove_r) / Flank_slope), " mm from the tip, floor to ", mm(Groove_end), " mm"));
echo(str("Seat: the DWV9000 stops at ", mm(Seat), " mm from the tip; flange ", mm(Flange_d), " mm across, top face at ", mm(Flange_top), " mm"));
echo(str("Hose thread: left-hand, ", Pitch, " mm pitch, ", mm(thread_length), " mm long (", Thread_turns, " turns)"));
echo(str("Thread crests ", mm(2 * crest_r), " mm and roots ", mm(2 * root_r), " mm across, ", mm(Thread_clearance),
    " mm inside the stock end's thread; bore ", mm(Thread_bore), " mm"));
echo(str("Overall length ", mm(top), " mm"));

color("#1d9e75") plug();

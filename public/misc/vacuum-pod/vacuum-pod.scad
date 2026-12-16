// Double-sided vacuum pod
// A square, 3D-printed vacuum pod that holds itself down as well as the work,
// so it needs no dogs or clamps: it works on any smooth, airtight surface.
// Each face has a groove round its edge, holding a loop of round foam cord as
// the seal, and just inside that a channel, so that air can get out from
// under the work all round. The top face is also split into zones by grooves
// between them, Zones_x by Zones_y, so that its cord can go round the whole
// face or, for smaller work, round any block of whole zones that takes in the
// zone with the hole. By default there are two, front and back, so the cord
// goes round the whole face or round just the front half, away from the
// fitting. Each zone has its own loop of channel, and short links join each
// to the grooves between it and its neighbours, so that with the cord round
// several zones, they all pull. The rest of each face is flat, so there's
// little to coat and the work is supported all over. A hole on the front of
// the hole's zone's channel joins it to a duct that runs across the pod from
// a 1/4" NPT fitting threaded into the back face: a push-to-connect fitting,
// or a quick-connect insert so the pod unplugs from its hose. Where the hole
// is over the straight front of the bottom face's channel, in the front row,
// it runs on through to that channel; elsewhere a second hole drops to that
// channel from the duct, just in front of the port.
//
// Set the pod on the surface, lay the work on it and switch the vacuum on: the
// bottom seal pulls the pod down onto the surface and the top seal pulls the
// work down onto the pod, both at once. Nothing grips until the work covers
// the top seal, so place both before switching on. Switch off, or unplug the
// fitting, to release them. For the top face, cut a long loop of cord to go
// round the whole face, past the ends of the grooves between the zones, or a
// shorter one to go round a block of zones, along the grooves between them;
// the build notes give the lengths. The bottom face always seals round its
// whole face, to hold the pod down as hard as it can.
//
// Each face holds in proportion to the area inside its seal, and only the
// friction under the bottom face stops the pod sliding, so keep cuts light and
// the surface clean. Laminate, melamine, glass and varnished tops work, where
// bare MDF or plywood leaks through its face. On an MFT-style top, the default
// pod's bottom seal fits between two rows of holes, so it can sit anywhere
// along the gap between them. The fitting stays within the pod's thickness, so
// work can overhang every side.
//
// On a top that leaks, such as bare MDF, or to stop the pod sliding, stand it
// on its MFT platform: a flat bed for the bottom seal, with low stops at its
// corners that box the pod in, and two pads that the tightening dogs from the
// vacuum puck MFT mount clamp to an MFT-style top. Each dog is an M6 rod with
// a knurled knob under the table and a flangeless one on the pad. By default
// the dogs go in two neighbouring holes, one either side of the pod, which is
// narrow enough along X for their 30 mm knobs to clear it. The vacuum still
// holds the pod down, and nothing fastens it to the platform: the stops only
// keep it from sliding, and leave the middle of each side open for the knobs
// and the fitting.
//
// All dimensions are millimetres. Z is up and the table top is Z=0. The pod is
// centred on the origin, with its fitting in the back face (+Y).
//
// View = Pod is the part to print. It prints as modelled, bottom face down,
// with no supports. The bottom face's grooves and channel have round sides
// meeting in a point, and the duct is a teardrop, so they close over
// a step at a time rather than as bridges. The top face's grooves and channel
// print on the layers below them: its grooves are flat-bottomed, so that the
// floor stays flat where they cross, and its channels are round-bottomed. Air leaks
// through a print's walls and infill, so print it to be airtight: in PETG,
// ASA or ABS, with
// extra walls, more top and bottom layers in a concentric pattern, the nozzle a
// little hotter, a slight over-extrusion, and an infill such as cubic that
// closes off its cells. vacuum-pod.3mf beside this file is a Bambu Studio
// project of the default pod set up that way. Then seal every surface with two
// or three coats of polycrylic, inside the port, duct and hole too, blowing the
// hole and channels clear after each coat. Wrap the fitting's thread in PTFE
// tape.
//
// View = MFT platform is the platform to print. It prints as modelled,
// underside down, with no supports. The bed's top face is what the bottom
// seal pulls against, so print it solid, with a concentric top surface,
// whose rings run along the seal rather than under it, and coat it like the
// pod. vacuum-pod-platform.3mf beside this file is a Bambu Studio project of
// the default platform set up that way, and vacuum-pod-and-platform.3mf has
// the default pod and platform on one plate, with the same settings.

/* [View] */
// Assembly shows the pod on a patch of table with work on top, before the vacuum pulls them down onto the cords; Assembly on the MFT platform stands it on its platform, held to the table by two tightening dogs. Pod and MFT platform are the parts to print.
View = "assembly"; // [assembly:Assembly with table and work, platform_assembly:Assembly on the MFT platform, pod:Pod (print this), platform:MFT platform (print this)]
// Separation of the assembly's parts, in percent. Zero is assembled.
Explode = 0; // [0:1:100]
// How many zones the top face's cord goes round in the assemblies, along X, in a block that takes in the hole's zone. 0 is all of them.
Cord_zones_x = 0; // [0:1:10]
// How many zones the top face's cord goes round in the assemblies, along Y. 0 is all of them.
Cord_zones_y = 0; // [0:1:10]

/* [Pod] */
// Pod length, along X. 60 mm leaves room for the MFT platform's dog knobs in the holes either side. A 75 mm pod fits the platform with its dogs at diagonal corners of a square of holes instead, one pitch apart both ways.
Pod_length = 60; // [40:0.5:200]
// Pod width, along Y, front to back. The fitting is in the back face.
Pod_width = 75; // [40:0.5:200]
// Pod thickness. The port runs in between the two grooves, so it sets the least thickness.
Pod_thickness = 28; // [20:0.5:60]

/* [Seals] */
// Foam cord diameter. 6.35 mm is 1/4 inch.
Cord_diameter = 6.35; // [2:0.05:15]
// Groove width. A little under the cord's diameter, so the cord grips its walls.
Groove_width = 6; // [2:0.05:15]
// Groove depth. The cord stands proud of each face by its diameter less this, and compresses that much before the face lands. At least half the cord's diameter, to hold it. In the top face the grooves are flat-bottomed at this depth, so that the floor stays flat where they cross. In the bottom face it's the depth of a half-round seat for the cord, and a point beyond it, so that the groove prints without support, takes the groove about 1.4 mm deeper at its centre line.
Groove_depth = 3.5; // [1:0.1:15]
// Material between each groove and the pod's outside.
Rim_width = 4; // [1.5:0.1:15]
// Plan radius of the grooves' centre lines at the corners, where the cord bends. The pod's corners follow it.
Seal_bend_radius = 10; // [3:0.5:40]
// Zones across the top face along X, split by grooves along Y. Its cord can go round the whole face or, for smaller work, round any block of whole zones that takes in the hole's zone. The grooves between the zones bend into each zone at the seal bend radius, so the cord can turn at any of their crossings. The bottom face has none: it prints face down, where the bends would leave points of plastic hanging over nothing.
Zones_x = 1; // [1:1:10]
// Zones across the top face along Y, front to back, split by grooves along X. Two give a groove across the middle, so the cord can go round the whole face or round just the front half.
Zones_y = 2; // [1:1:10]

/* [Channels] */
// Channel width. The channel round each face, just inside its groove, is round-bottomed in the top face, half as deep as it's wide. In the bottom face its round sides meet in a point, so that it prints without support, about three-quarters as deep as it's wide.
Channel_width = 6; // [2:0.1:12]
// Land between each channel and its groove.
Channel_land = 3; // [1:0.5:15]

/* [Air path] */
// Diameter of the hole on the front of the channel round the hole's zone, which joins it to the duct and the bottom face's channel.
Hole_diameter = 6; // [2:0.1:15]
// The zone with the hole, counted from the left (-X). 0 is the middle one, or the one left of the middle for an even count. The top face's cord must go round it.
Hole_zone_x = 0; // [0:1:10]
// The zone with the hole, counted from the front (-Y). 0 is the middle one, or the one in front of the middle for an even count. Where it's over the straight front of the bottom face's channel, in the front row, the hole runs straight through to that channel; elsewhere a second hole drops from the duct to the back of that channel.
Hole_zone_y = 1; // [0:1:10]
// Diameter of the duct across the pod from the port to the hole.
Duct_diameter = 6; // [3:0.1:12]
// Port diameter at the face, for a 1/4" NPT male thread to cut its own thread into, or for a 1/4" NPT tap. It narrows by 1/16 of its depth, as the thread does.
Port_hole = 11.6; // [8:0.05:16]
// Port depth into the pod. At least 1 mm longer than the fitting's 9 mm of thread, so it doesn't bottom out.
Port_depth = 14; // [10:0.5:30]
// Fitting hex across flats, for the assembly. An estimate: measure yours.
Fitting_hex = 14.3; // [8:0.1:30]
// How far the fitting stands out from the pod, without its tube, for the assembly. An estimate: measure yours.
Fitting_projection = 22; // [5:0.5:60]

/* [Table and work] */
// Centre-to-centre spacing of the table's holes, for the assembly and to check the bottom seal fits between them. MFT-style tops use 96 mm.
Hole_pitch = 96; // [20:0.5:200]
// Table hole diameter. MFT-style tops use 20 mm.
Table_hole_diameter = 20; // [5:0.5:40]
// Table top thickness, for the assembly.
Table_thickness = 19; // [10:0.5:40]
// Work length, for the assembly.
Work_length = 160; // [40:1:600]
// Work width, for the assembly.
Work_width = 110; // [40:1:600]
// Work thickness, for the assembly.
Work_thickness = 18; // [3:0.5:100]

/* [MFT platform] */
// Thickness of the platform's bed and dog pads. 6 mm matches the vacuum puck MFT mount's wings, so the same dog rods fit.
Platform_thickness = 6; // [3:0.5:20]
// Height of the stops above the bed. The pod rests on its bottom cord until the vacuum pulls it down, so they must stand taller than the cord stands proud.
Stop_height = 6; // [1:0.5:20]
// Thickness of the stops' walls.
Stop_wall = 3; // [1.5:0.5:10]
// Gap all round between the pod and the stops.
Stop_clearance = 0.5; // [0:0.1:3]
// Hole pitches between the two dogs along X. One along X and none along Y puts them in two neighbouring holes, one either side of the pod. With an odd number both ways, the pod sits in the middle of a square of holes, the dogs at two of its corners, which suits pods too long to go between neighbouring holes.
Pitches_x = 1; // [0:1:6]
// Hole pitches between the two dogs along Y, front to back.
Pitches_y = 0; // [0:1:6]
// Pad hole width for the dog's M6 rod.
Rod_hole = 7; // [6.2:0.1:12]
// Slot length in dog 2's hole, toward +X (and +Y), along the line between the dogs, for table holes off their nominal spacing. Dog 1's hole stays round, so the platform can't slide. Zero leaves both round: their play on the rods takes about 1 mm either way, plenty between neighbouring holes.
Slot_length = 0; // [0:0.5:30]
// Top knob diameter. Each pad is 3 mm larger in radius.
Knob_diameter = 30; // [16:0.5:50]
// Top knob height above the pad.
Knob_height = 20; // [5:0.5:50]
// Smallest gap allowed between a knob and the stops, pod or fitting.
Knob_clearance = 2; // [0:0.5:10]

/* [Hidden] */

drawing_pass = !is_undef($misc_drawing) && $misc_drawing;
$fn = 48;
eps = 0.01;

// 1/4" NPT male thread on the reference fitting, and a stub of its tube.
npt_major = 13.7;
npt_length = 10;
npt_taper = 1 / 16;
fitting_standoff = 1;
tube_d = 6.35;
tube_stub = 20;
// Least plastic between the port's thread and each groove floor, and between
// the duct and each face's channels.
min_cover = 2.5;
port_chamfer = 1;
// The slope, in degrees from the face, of the points over the bottom face's
// grooves and channel and over the duct, and of the countersinks' sides. At
// 50 degrees they print without support, well clear of a slicer's 40-degree
// overhang limit.
roof_angle = 50;
// The countersinks' sides, in degrees from the hole's axis.
sink_angle = 90 - roof_angle;

function r1(x) = round(x * 10) / 10;
function r2(x) = round(x * 100) / 100;

assembly = View == "assembly";
on_platform = View == "platform_assembly";
platform_view = on_platform || View == "platform";
explode = assembly || on_platform ? Explode / 100 * 50 : 0;

top_groove_floor = Pod_thickness - Groove_depth;
// The bottom face prints on the plate, so its grooves and channel close over
// as the pod prints. Their round sides meet beyond their centre in a point
// whose sides slope at roof_angle, cut off flat where it's point_tip wide:
// each layer of the point steps in by less than the layer height, so they
// close without a bridge. The top face's grooves and channel print on the
// layers below them, so they need no point. Its grooves are flat-bottomed, so
// that where the grooves between zones meet each other and the side grooves,
// the floor stays flat: round floors crossing leave ridges and points of
// plastic standing up between them. Its channels are simply round-bottomed.
point_tip = 0.4;
// The depth of such a point, with sides of radius r centred c into the pod.
function point_depth(r, c) = c + r / cos(roof_angle) - point_tip / 2 * tan(roof_angle);
// In the bottom face, each groove has straight walls from the face, then a
// half-round seat for the cord at Groove_depth, its centre a hair inside the
// face, then the point. In the top face, it's flat-bottomed at Groove_depth.
groove_r = Groove_width / 2;
groove_centre = max(Groove_depth - groove_r, 0.05);
bottom_groove_depth = point_depth(groove_r, groove_centre);
// Each channel's sides are centred a hair outside the face, so that their
// widest part doesn't lie exactly in the face.
channel_r = Channel_width / 2;
channel_centre = -0.02;
bottom_channel_depth = point_depth(channel_r, channel_centre);
top_channel_depth = channel_centre + channel_r;
top_channel_floor = Pod_thickness - top_channel_depth;

// Each groove's centre line is a rounded rectangle Rim_width + Groove_width / 2
// in from the pod's edge; the pod's corners and the grooves' edges are
// concentric with its corners, so the rim and groove keep their widths.
seal_inset = Rim_width + Groove_width / 2;
corner_r = Seal_bend_radius + seal_inset;
seal_l = Pod_length - 2 * seal_inset;
seal_w = Pod_width - 2 * seal_inset;
// A cord's length round a seal l by w along its centre line, and the area it
// pulls on, inside that line.
function seal_cord(l, w) = 2 * (l + w) - (8 - 2 * PI) * Seal_bend_radius;
function seal_pull(l, w) = l * w - (4 - PI) * Seal_bend_radius * Seal_bend_radius;
cord_length = seal_cord(seal_l, seal_w);
cord_proud = Cord_diameter - Groove_depth;
seal_area = seal_pull(seal_l, seal_w);
// Across the cord's outside: the work must cover it, and the surface under
// the pod must be solid out to it.
cord_outer_l = seal_l + Cord_diameter;
cord_outer_w = seal_w + Cord_diameter;
// The top face's zones: grooves along the grid lines split the seal's centre
// line into Zones_x by Zones_y rounded rectangles, zone_l by zone_w, each with
// corners of the seal bend radius. Zones are counted from 0 at the front left.
// A cord round a block of a by b zones follows a rounded rectangle a * zone_l
// by b * zone_w.
zones = Zones_x * Zones_y;
zone_l = seal_l / Zones_x;
zone_w = seal_w / Zones_y;
function grid_x(i) = -seal_l / 2 + i * zone_l;
function grid_y(j) = -seal_w / 2 + j * zone_w;
function zone_centre(i, j) = [grid_x(i + 0.5), grid_y(j + 0.5)];
// The hole's zone, and the smallest seal: round that zone alone.
hole_i = (Hole_zone_x == 0 ? ceil(Zones_x / 2) : Hole_zone_x) - 1;
hole_j = (Hole_zone_y == 0 ? ceil(Zones_y / 2) : Hole_zone_y) - 1;
// The block of zones the assemblies' top cord goes round: cord_a by cord_b
// zones, as near centred on the hole's zone as the face allows.
cord_a = Cord_zones_x == 0 ? Zones_x : Cord_zones_x;
cord_b = Cord_zones_y == 0 ? Zones_y : Cord_zones_y;
function block_start(h, n, count) = max(0, min(h - floor((n - 1) / 2), count - n));
cord_i0 = block_start(hole_i, cord_a, Zones_x);
cord_j0 = block_start(hole_j, cord_b, Zones_y);
cord_block = [grid_x(cord_i0 + cord_a / 2), grid_y(cord_j0 + cord_b / 2)];
// Inside the grooves round the whole face, and round each zone of the top
// face.
inner_l = Pod_length - 2 * (Rim_width + Groove_width);
inner_w = seal_w - Groove_width;
inner_r = Seal_bend_radius - Groove_width / 2;
// The centre line of each channel: a rounded rectangle Channel_land plus half
// a channel inside the grooves, with corners no tighter than the channel's
// width, so that its sweep doesn't fold on itself. There's one round the
// whole face, and in the top face, one round each zone. A zone at the edge
// has its outer sides in line with the whole face's.
ring_l = inner_l - 2 * (Channel_land + channel_r);
ring_w = inner_w - 2 * (Channel_land + channel_r);
function ring_radius(l, w) = min(max(Channel_width, inner_r - Channel_land - channel_r), l / 2, w / 2);
ring_r = ring_radius(ring_l, ring_w);
zone_ring_l = zone_l - Groove_width - 2 * (Channel_land + channel_r);
zone_ring_w = zone_w - Groove_width - 2 * (Channel_land + channel_r);
zone_ring_r = ring_radius(zone_ring_l, zone_ring_w);
// A link runs from the middle of each side of a zone's channel into the
// groove between it and the next zone, ending 0.3 mm past the groove's wall,
// so that with the cord round several zones, air gets from each to the next
// through the empty grooves between them. It's set link_lift out of the face,
// so that its floor stays a hair clear of the channel's.
link_start = max(groove_r - 0.3, groove_r / 2);
link_lift = 0.1;
// The hole sits on the front of the hole's zone's channel, in the middle.
// In the front row, while it's on the straight front of the bottom face's
// channel, it runs straight through the pod, joining both faces' channels.
// Otherwise it runs down only to the duct, and a second hole, the drop,
// runs from the duct down to the back of the bottom face's channel, where the
// duct passes over it. Each countersink dishes its hole into the channel,
// stopping half the land short of the groove, and no deeper than the top
// face's shallower channel.
hole_x = zone_centre(hole_i, hole_j)[0];
hole_y = zone_centre(hole_i, hole_j)[1] - zone_ring_w / 2;
through = hole_j == 0 && abs(hole_x) + Hole_diameter / 2 <= ring_l / 2 - ring_r;
drop = [0, ring_w / 2];
sink_d = max(Hole_diameter, min(Hole_diameter + 2 * top_channel_depth * tan(sink_angle), Channel_width + Channel_land));
sink_depth = (sink_d - Hole_diameter) / 2 / tan(sink_angle);

port_end_y = Pod_width / 2 - Port_depth;
port_mouth_r = Port_hole / 2 + port_chamfer;
hex_corner_r = Fitting_hex / sqrt(3);
fitting_reach = Pod_width / 2 + Fitting_projection + tube_stub;
// The port runs between the faces' grooves and channels, centred between the
// bottom face's cuts and the top face's shallower ones, so that the fitting's
// thread has as much plastic above it as below. The pod's least thickness
// leaves min_cover on both sides.
top_groove_depth = Groove_depth;
bottom_cut = max(bottom_groove_depth, bottom_channel_depth);
top_cut = max(top_groove_depth, top_channel_depth);
port_z = (bottom_cut + Pod_thickness - top_cut) / 2;
min_thickness = bottom_cut + top_cut + 2 * min_cover + npt_major;
hex_room = min(port_z, Pod_thickness - port_z);
// The clear space between neighbouring rows of the table's holes.
hole_gap = Hole_pitch - Table_hole_diameter;
seal_small = min(cord_outer_l, cord_outer_w);
seal_big = max(cord_outer_l, cord_outer_w);

assert(Groove_width <= Cord_diameter, "The grooves must be no wider than the cord, or the cord won't grip them.");
assert(Groove_depth >= Cord_diameter / 2, "The grooves must be at least half the cord's diameter deep to hold it.");
assert(cord_proud >= 0.5, "The cord must stand at least 0.5 mm proud of each face to seal. Make the grooves shallower.");
assert(Groove_width / 2 < Seal_bend_radius, "The grooves' inner edges need a corner radius: raise the seal bend radius above half the groove width.");
assert(Seal_bend_radius <= min(seal_l, seal_w) / 2,
    str("The seal bend radius can be no more than half the seal's shorter side, ", r1(min(seal_l, seal_w) / 2),
        " mm, or the grooves run out through the pod's walls. Make the radius smaller or the pod bigger."));
assert(Zones_x == 1 || zone_l >= 2 * Seal_bend_radius + 1,
    "The zones are too narrow along X for the grooves between them to bend into each zone. Make the pod longer, the seal bend radius smaller or the zones along X fewer.");
assert(Zones_y == 1 || zone_w >= 2 * Seal_bend_radius + 1,
    "The zones are too narrow along Y for the grooves between them to bend into each zone. Make the pod wider, the seal bend radius smaller or the zones along Y fewer.");
assert(min(ring_l, ring_w) >= 2 * Channel_width,
    "There's no room for the channels inside the grooves. Make the pod bigger, or the rim, grooves, channels or land narrower.");
assert(zones == 1 || min(zone_ring_l, zone_ring_w) >= 2 * Channel_width,
    "There's no room for a channel inside the grooves round each zone. Make the pod bigger or the zones fewer, or the rim, grooves, channels or land narrower.");
assert(Hole_zone_x <= Zones_x, "The hole's zone must be one of the zones along X.");
assert(Hole_zone_y <= Zones_y, "The hole's zone must be one of the zones along Y.");
assert(Cord_zones_x <= Zones_x, "The top cord can't go round more zones along X than there are.");
assert(Cord_zones_y <= Zones_y, "The top cord can't go round more zones along Y than there are.");
assert(Port_depth >= npt_length - fitting_standoff + 1,
    str("The port must run at least 1 mm past the fitting's thread, which reaches ", npt_length - fitting_standoff,
        " mm in, or the fitting bottoms out. Make it at least ", npt_length - fitting_standoff + 1, " mm deep."));
assert(port_z - npt_major / 2 - bottom_cut >= min_cover - eps,
    str("The pod is too thin for the port to run in between its two faces' grooves and channels. Make it at least ", r1(min_thickness),
        " mm thick, or the grooves shallower or the channels narrower."));
// The duct runs across the pod under the top face's grooves between zones and
// over both faces' channels.
assert(port_z + Duct_diameter / 2 / cos(roof_angle) <= min(top_channel_floor, zones > 1 ? top_groove_floor : Pod_thickness) - min_cover
        && port_z - Duct_diameter / 2 >= bottom_channel_depth + min_cover,
    "The duct comes too close to the channels or the grooves between zones. Make the pod thicker, or the channels or duct narrower.");
// The drop sits in front of the port, under the duct, clear of the fitting's
// thread.
assert(through || drop[1] + Hole_diameter / 2 + 1 <= Pod_width / 2 - (npt_length - fitting_standoff),
    "The hole down to the bottom face's channel would cut into the fitting's thread. Make the rim, grooves, land or channels wider, or move the hole to a front zone.");
assert(Duct_diameter <= Port_hole - 1, "The duct must be narrower than the port.");
assert(Hole_diameter / 2 + 1 <= channel_r + Channel_land, "The hole must stay 1 mm clear of the grooves. Make it smaller, or the channels or land wider.");
assert(port_mouth_r + 2 <= Pod_length / 2 - corner_r,
    str("The port must stay 2 mm clear of the pod's rounded corners. Make the pod at least ", r1(2 * (corner_r + port_mouth_r + 2)),
        " mm long, or the seal bend radius smaller."));

// --- MFT platform ---

// The tightening dogs, from the shared Onshape document the vacuum puck MFT
// mount follows: both knobs take an M6 rod in a 6.15 mm bore with a captive
// 9.93 mm (across flats) nut, and the bottom knob's 20 mm boss locates in the
// table hole, centring the rod.
rod_d = 6;
knob_bore = 6.15;
knob_nut_flats = 9.93;
top_knob_nut_depth = 10;
bottom_knob_d = 30;
bottom_knob_h = 13.5;
bottom_ring_d = 21;
bottom_ring_h = 3;
bottom_boss_d = 20;
bottom_boss_h = 4;
bottom_knob_nut_depth = 8;
pad_margin = 3;
// A chamfer round the top of the stops' inner faces, to lead the pod in.
stop_lead_in = 1;
// Bed beyond the stops' outsides. (Stops flush with the bed's edge meet the
// hull to the pads at a tangent, which the engine meshes with slivers.)
bed_margin = 2;

knob_r = Knob_diameter / 2;
pad_r = knob_r + pad_margin;
knob_top = Platform_thickness + Knob_height;
// The stops, the pocket inside them and the bed round them are all
// concentric with the pod's corners, so the walls keep their thickness round
// the bends.
stops_l = Pod_length + 2 * (Stop_clearance + Stop_wall);
stops_w = Pod_width + 2 * (Stop_clearance + Stop_wall);
stops_r = corner_r + Stop_clearance + Stop_wall;
bed_l = stops_l + 2 * bed_margin;
bed_w = stops_w + 2 * bed_margin;
bed_r = stops_r + bed_margin;
pocket_l = Pod_length + 2 * Stop_clearance;
pocket_w = Pod_width + 2 * Stop_clearance;
pocket_r = corner_r + Stop_clearance;
// The dogs sit in table holes whole pitches apart, symmetric about the pod's
// centre: dog 1, always round-holed, toward -X (and -Y), and dog 2, which may
// be slotted, toward +X (and +Y). The slot runs along the line through both
// dogs, which passes through the pod's centre, so dog 2's knob is nearest the
// pod at the slot's inner end.
dog_dx = Pitches_x * Hole_pitch / 2;
dog_dy = Pitches_y * Hole_pitch / 2;
dogs = [[-dog_dx, -dog_dy], [dog_dx, dog_dy]];
dog_spacing = norm([2 * dog_dx, 2 * dog_dy]);
function dog_slot(i) = i == 1 ? Slot_length : 0;
function slot_end(i, t) = dogs[i] + t * dog_slot(i) / 2 * dogs[i] / max(norm(dogs[i]), eps);
pad_ends = [for (i = [0:1], t = [-1, 1]) slot_end(i, t)];
plat_min = [min(-bed_l / 2, min([for (e = pad_ends) e[0]]) - pad_r), min(-bed_w / 2, min([for (e = pad_ends) e[1]]) - pad_r)];
plat_max = [max(bed_l / 2, max([for (e = pad_ends) e[0]]) + pad_r), max(bed_w / 2, max([for (e = pad_ends) e[1]]) + pad_r)];
// Plan distance from a point to a rounded rectangle centred on the origin,
// negative inside it.
function rounded_gap(p, l, w, r) = norm([max(abs(p[0]) - (l / 2 - r), 0), max(abs(p[1]) - (w / 2 - r), 0)]) - r;
// Plan distance from a point to an axis-aligned box, zero inside it.
function box_gap(p, x0, x1, y0, y1) = norm([max(x0 - p[0], 0, p[0] - x1), max(y0 - p[1], 0, p[1] - y1)]);
// Plan distance from a point q, relative to a quarter disc's centre and
// turned so the quarter lies toward +X and +Y, to that quarter of a disc of
// radius r.
function quarter_gap(q, r) = q[0] >= 0 && q[1] >= 0 ? max(norm(q) - r, 0)
    : norm([q[0] < 0 ? q[0] : max(q[0] - r, 0), q[1] < 0 ? q[1] : max(q[1] - r, 0)]);
// Plan distance from a point to the nearest corner stop.
stop_centre = [Pod_length / 2 - corner_r, Pod_width / 2 - corner_r];
function stops_gap(p) = min([for (sx = [-1, 1], sy = [-1, 1]) quarter_gap([sx * p[0] - stop_centre[0], sy * p[1] - stop_centre[1]], stops_r)]);
// Closest a dog's knob comes to the pod, wherever it sits inside the stops,
// to the stops, and to the fitting and its tube, sampled along its slot.
function knob_gap(i) = min([for (t = [-1:0.5:1])
    min(rounded_gap(slot_end(i, t), pocket_l, pocket_w, pocket_r), stops_gap(slot_end(i, t)))]) - knob_r;
function knob_fitting_gap(i) = min([for (t = [-1:0.5:1])
    box_gap(slot_end(i, t), -hex_corner_r, hex_corner_r, Pod_width / 2, fitting_reach)]) - knob_r;
platform_pod_z = Platform_thickness + cord_proud + 0.1;

if (platform_view) {
    assert(Pitches_x + Pitches_y >= 1, "The dogs need at least one hole pitch between them.");
    assert(Stop_height >= cord_proud + 1,
        str("The stops must stand at least 1 mm taller than the bottom cord stands proud, ", r2(cord_proud), " mm, to hold the pod before the vacuum pulls it down."));
    assert(Pod_length / 2 - corner_r >= hex_corner_r + 1, "The back stops would touch the fitting. Make the pod longer, or the seal bend radius smaller.");
    assert(knob_top + 1 <= Platform_thickness + Pod_thickness, "The dog knobs must sit below the pod's top face, so that work can overhang them.");
    for (i = [0:1]) {
        assert(knob_gap(i) >= Knob_clearance,
            str("Dog ", i + 1, "'s knob would hit the pod or a stop",
                dog_slot(i) > 0 ? " at the inner end of its slot" : "", ". Make the pod smaller or the stops thinner, or increase the hole pitches between the dogs",
                dog_slot(i) > 0 ? ", or shorten the slot." : "."));
        // The vacuum pulls the pod, and the fitting with it, down onto the bed.
        assert(knob_top + Knob_clearance <= Platform_thickness + port_z - hex_corner_r || knob_fitting_gap(i) >= Knob_clearance,
            str("Dog ", i + 1, "'s knob would hit the fitting. Change the hole pitches between the dogs."));
    }
}

// Legend colours as 0-255 RGB. Repeated pieces get their own colour within
// 3/255 of the legend colour, so the viewer can select each one.
pod_rgb = [208, 106, 31];
cord_rgb = [71, 76, 85];
fitting_rgb = [168, 134, 44];
table_rgb = [201, 195, 182];
work_rgb = [181, 136, 84];
platform_rgb = [63, 143, 63];
top_knob_rgb = [47, 109, 179];
bottom_knob_rgb = [123, 82, 171];
rod_rgb = [178, 68, 58];
function shade(base, k) = base + [0, 0, k];
function hex2(n) = str("0123456789abcdef"[floor(n / 16)], "0123456789abcdef"[n % 16]);
function hex_color(c) = str("#", hex2(c[0]), hex2(c[1]), hex2(c[2]));
module paint(rgb) color(rgb / 255) children();

// --- Pod ---

module rounded_rect(l, w, r) {
    rr = max(0, min(r, l / 2 - eps, w / 2 - eps));
    // A hull of corner circles rather than offset(): in openrscad-engine 0.14,
    // offset()'s output can come out wrong when something is later subtracted
    // from it.
    if (rr > 0) hull() for (x = [-1, 1] * (l / 2 - rr), y = [-1, 1] * (w / 2 - rr)) translate([x, y]) circle(r = rr);
    else square([l, w], center = true);
}

// Sweeps a cross-section round a rounded rectangle l by w, with corners of
// radius bend, centred on the origin: straight lengths along each side and a
// quarter turn at each corner. The cross-section is the child, drawn in 2D
// across the path (x) and up from the plane z = 0 (y), reaching no more than
// reach from its origin. The straight lengths reach 0.1 mm into the corners,
// so they overlap rather than meet face to face.
module loop_sweep(l, w, bend, reach) {
    sx = l / 2 - bend;
    sy = w / 2 - bend;
    box = bend + reach + 1;
    for (y = [-1, 1] * w / 2) translate([-sx - 0.1, y, 0]) rotate([90, 0, 90]) linear_extrude(height = 2 * sx + 0.2) children();
    for (x = [-1, 1] * l / 2) translate([x, sy + 0.1, 0]) rotate([90, 0, 0]) linear_extrude(height = 2 * sy + 0.2) children();
    for (cx = [-1, 1], cy = [-1, 1]) translate([cx * sx, cy * sy, 0]) intersection() {
        rotate_extrude() translate([bend, 0]) children();
        translate([cx > 0 ? 0 : -box, cy > 0 ? 0 : -box, -box]) cube([box, box, 2 * box]);
    }
}

// The grooves between the top face's zones, swept like loop_sweep: a
// straight length along each grid line inside the seal, from one side of the
// face to the other, and at each node where grooves meet, except the face's
// corners, a quarter turn of radius bend into each zone that meets there,
// which rounds the inside corners, as on a grid of pads such as a V-Clamp's.
// A cord round a block of zones turns round the ones at the block's corners.
// The straight lengths reach 0.1 mm into the turns at the face's sides.
module grid_sweep(bend, reach) {
    sx = seal_l / 2 - bend;
    sy = seal_w / 2 - bend;
    box = bend + reach + 1;
    for (j = [1:1:Zones_y - 1]) translate([-sx - 0.1, grid_y(j), 0]) rotate([90, 0, 90]) linear_extrude(height = 2 * sx + 0.2) children();
    for (i = [1:1:Zones_x - 1]) translate([grid_x(i), sy + 0.1, 0]) rotate([90, 0, 0]) linear_extrude(height = 2 * sy + 0.2) children();
    // At node (i, j), the zone toward (qx, qy) is zone (i or i - 1, j or j - 1).
    for (i = [0:Zones_x], j = [0:Zones_y], qx = [-1, 1], qy = [-1, 1]) {
        zi = qx > 0 ? i : i - 1;
        zj = qy > 0 ? j : j - 1;
        corner = (i == 0 || i == Zones_x) && (j == 0 || j == Zones_y);
        if (!corner && zi >= 0 && zi < Zones_x && zj >= 0 && zj < Zones_y)
            translate([grid_x(i) + qx * bend, grid_y(j) + qy * bend, 0]) intersection() {
                rotate_extrude() translate([bend, 0]) children();
                translate([qx > 0 ? -box : 0, qy > 0 ? -box : 0, -box]) cube([box, box, 2 * box]);
            }
    }
}

// The links from zone (i, j)'s channel into the grooves between it and its
// neighbours, from the middle of each side.
module zone_links(i, j, pointed) {
    c = zone_centre(i, j);
    translate([0, 0, -link_lift]) {
        if (j < Zones_y - 1) translate([c[0], grid_y(j + 1) - link_start, 0]) rotate([90, 0, 0])
            linear_extrude(height = grid_y(j + 1) - link_start - c[1] - zone_ring_w / 2) section(channel_r, channel_centre, pointed);
        if (j > 0) translate([c[0], c[1] - zone_ring_w / 2, 0]) rotate([90, 0, 0])
            linear_extrude(height = c[1] - zone_ring_w / 2 - grid_y(j) - link_start) section(channel_r, channel_centre, pointed);
        if (i < Zones_x - 1) translate([c[0] + zone_ring_l / 2, c[1], 0]) rotate([90, 0, 90])
            linear_extrude(height = grid_x(i + 1) - link_start - c[0] - zone_ring_l / 2) section(channel_r, channel_centre, pointed);
        if (i > 0) translate([grid_x(i) + link_start, c[1], 0]) rotate([90, 0, 90])
            linear_extrude(height = c[0] - zone_ring_l / 2 - grid_x(i) - link_start) section(channel_r, channel_centre, pointed);
    }
}

// A groove's or channel's cross-section, from just outside the face: straight
// walls up to c, then round sides of radius r centred there, either meeting
// in the point or rounding off in a half circle. The point's sides are
// tangent to the round ones. It's a single polygon because the engine meshes
// the sweep of a 2D union with non-manifold edges where the straight lengths
// meet the corners.
module section(r, c, pointed) {
    top = point_depth(r, c);
    n = ceil((90 - roof_angle) / 7.5);
    step = (90 - roof_angle) / n;
    polygon(pointed
        ? concat(
            [[-r, -0.05]],
            [for (i = [0:n]) [r * cos(180 - i * step), c + r * sin(180 - i * step)]],
            [[-point_tip / 2, top], [point_tip / 2, top]],
            [for (i = [0:n]) [r * cos(90 - roof_angle - i * step), c + r * sin(90 - roof_angle - i * step)]],
            [[r, -0.05]])
        : concat(
            [[-r, -0.05]],
            [for (a = [180:-7.5:0]) [r * cos(a), c + r * sin(a)]],
            [[r, -0.05]]));
}

// The cutters for one face, with the face at z = 0 and the pod above it:
// pointed for the bottom face, and for the top face flat-bottomed grooves
// and a round-bottomed channel, split into zones if grid is set.
module face_cuts(pointed, grid = false) {
    groove_reach = max(Groove_width, bottom_groove_depth);
    channel_reach = max(Channel_width, bottom_channel_depth);
    loop_sweep(seal_l, seal_w, Seal_bend_radius, groove_reach) groove_section(pointed);
    if (grid && zones > 1) {
        grid_sweep(Seal_bend_radius, groove_reach) groove_section(pointed);
        for (j = [0:Zones_y - 1], i = [0:Zones_x - 1]) {
            c = zone_centre(i, j);
            translate([c[0], c[1], 0]) loop_sweep(zone_ring_l, zone_ring_w, zone_ring_r, channel_reach) section(channel_r, channel_centre, pointed);
            zone_links(i, j, pointed);
        }
    } else loop_sweep(ring_l, ring_w, ring_r, channel_reach) section(channel_r, channel_centre, pointed);
}

// A groove's cross-section: pointed for the bottom face, flat-bottomed for
// the top.
module groove_section(pointed) {
    if (pointed) section(groove_r, groove_centre, true);
    else translate([-groove_r, -0.05]) square([Groove_width, Groove_depth + 0.05]);
}

// A circle with a point on top, its sides tangent to the circle and sloping
// at roof_angle, so a horizontal hole prints without support.
module teardrop(r) {
    n = 40;
    step = (360 - 2 * roof_angle) / n;
    polygon(concat([[0, r / cos(roof_angle)]],
        [for (i = [0:n]) [r * cos(90 + roof_angle + i * step), r * sin(90 + roof_angle + i * step)]]));
}

// A straight length of duct at the port's height, from a to b in plan and
// past b by past.
module duct_run(a, b, past) {
    d = b - a;
    translate([a[0], a[1], port_z]) rotate([0, 0, atan2(d[1], d[0]) + 90]) rotate([90, 0, 0])
        linear_extrude(height = norm(d) + past) teardrop(Duct_diameter / 2);
}

// A hole at p in plan, from the bottom face's channel if bottom is set, or
// else from the duct, to the top face's channel if top is set, or else to the
// duct, with an 80-degree countersink at each face it reaches. It starts
// where a countersink narrows to it, so that it leaves no ledge.
module hole_at(p, bottom, top) {
    hole_end = sink_depth > 0 ? sink_depth : channel_r / 2;
    z0 = bottom ? hole_end : port_z;
    z1 = top ? Pod_thickness - hole_end : port_z;
    translate([p[0], p[1], 0]) {
        translate([0, 0, z0]) cylinder(d = Hole_diameter, h = z1 - z0);
        if (sink_depth > 0) for (z = concat(bottom ? [-0.02] : [], top ? [Pod_thickness + 0.02] : []))
            translate([0, 0, z]) mirror([0, 0, z > 0 ? 0 : 1]) translate([0, 0, -sink_depth - 0.02])
                cylinder(d1 = Hole_diameter, d2 = Hole_diameter + 2 * (sink_depth + 0.02) * tan(sink_angle), h = sink_depth + 0.02);
    }
}

module air_path() {
    // The port in the back face, tapered like the thread, with a chamfer at
    // its mouth.
    translate([0, Pod_width / 2 + eps, port_z]) rotate([90, 0, 0]) {
        cylinder(d1 = Port_hole, d2 = Port_hole - Port_depth * npt_taper, h = Port_depth + eps);
        cylinder(d1 = Port_hole + 2 * port_chamfer, d2 = Port_hole, h = port_chamfer + eps);
    }
    // The duct, from just inside the port across the pod to just past the
    // hole. Off the port's line, it runs straight to the drop's place over the
    // back of the bottom face's channel, then turns toward the hole, running
    // on past the turn so that the two lengths overlap.
    start = [0, port_end_y + 1];
    if (hole_x == 0) duct_run(start, [hole_x, hole_y], Duct_diameter / 2);
    else {
        turn = [0, min(drop[1], start[1])];
        if (start[1] > turn[1]) duct_run(start, turn, Duct_diameter / 2 + 0.5);
        duct_run(turn, [hole_x, hole_y], Duct_diameter / 2);
    }
    hole_at([hole_x, hole_y], through, true);
    if (!through) hole_at(drop, true, false);
}

module pod() {
    difference() {
        linear_extrude(height = Pod_thickness) rounded_rect(Pod_length, Pod_width, corner_r);
        face_cuts(true);
        translate([0, 0, Pod_thickness]) mirror([0, 0, 1]) face_cuts(false, true);
        air_path();
    }
}

// --- MFT platform ---

// The bed, hulled to a pad round each dog's hole, so that each knob bears
// fully anywhere along its slot.
module platform_outline() {
    hull() {
        rounded_rect(bed_l, bed_w, bed_r);
        for (e = pad_ends) translate(e) circle(r = pad_r);
    }
}

// A quarter of a circle round each of the pod's corner centres, out to the
// stops' outsides: the stops, before the pocket is cut from their insides.
module stop_outlines() {
    for (sx = [-1, 1], sy = [-1, 1]) translate([sx * (Pod_length / 2 - corner_r), sy * (Pod_width / 2 - corner_r)]) intersection() {
        circle(r = stops_r);
        translate([sx > 0 ? 0 : -stops_r - 1, sy > 0 ? 0 : -stops_r - 1]) square(stops_r + 1);
    }
}

// The space for the pod inside the stops, with a chamfer round its top.
module pocket() {
    top = Platform_thickness + Stop_height;
    translate([0, 0, Platform_thickness]) linear_extrude(height = Stop_height + 1) rounded_rect(pocket_l, pocket_w, pocket_r);
    hull() {
        translate([0, 0, top - stop_lead_in]) linear_extrude(height = eps) rounded_rect(pocket_l, pocket_w, pocket_r);
        translate([0, 0, top]) linear_extrude(height = 1)
            rounded_rect(pocket_l + 2 * stop_lead_in, pocket_w + 2 * stop_lead_in, pocket_r + stop_lead_in);
    }
}

// One solid, cut down from the stops' height: the whole outline at full
// height, less everything above the bed but the stops, less the pocket and
// the dogs' holes. (Overlapping extrusions would leave internal faces in the
// engine's display mesh.)
module platform() {
    big = 4 * max(abs(plat_min[0]), abs(plat_min[1]), plat_max[0], plat_max[1]);
    difference() {
        linear_extrude(height = Platform_thickness + Stop_height) platform_outline();
        translate([0, 0, Platform_thickness]) linear_extrude(height = Stop_height + 1) difference() {
            square(big, center = true);
            stop_outlines();
        }
        pocket();
        for (i = [0:1]) hull() for (t = [-1, 1])
            translate(concat(slot_end(i, t), -eps)) cylinder(d = Rod_hole, h = Platform_thickness + 2 * eps);
    }
}

// --- Reference parts ---

// A foam cord swept round a groove's centre line, its centre at height z,
// round a seal l by w centred at c, the whole face by default:
// straight lengths along each side and a quarter torus at each corner. The
// straight lengths reach 0.1 mm into the corners, so they overlap rather than
// meet face to face, which the engine meshes with non-manifold edges.
module cord(z, l = seal_l, w = seal_w, c = [0, 0]) {
    r = Cord_diameter / 2;
    sx = l / 2 - Seal_bend_radius;
    sy = w / 2 - Seal_bend_radius;
    translate([c[0], c[1], z]) {
        for (y = [-1, 1] * w / 2) translate([-sx - 0.1, y, 0]) rotate([0, 90, 0]) cylinder(r = r, h = 2 * sx + 0.2, $fn = 24);
        for (x = [-1, 1] * l / 2) translate([x, -sy - 0.1, 0]) rotate([-90, 0, 0]) cylinder(r = r, h = 2 * sy + 0.2, $fn = 24);
        for (cx = [-1, 1], cy = [-1, 1]) translate([cx * sx, cy * sy, 0]) intersection() {
            rotate_extrude($fn = 48) translate([Seal_bend_radius, 0]) circle(r = r, $fn = 24);
            translate([cx > 0 ? 0 : -corner_r, cy > 0 ? 0 : -corner_r, -r]) cube([corner_r, corner_r, 2 * r]);
        }
    }
}

// The fitting, built along +Y out of the back face: the thread inside the
// port, then the hex, body, collar and a stub of tube.
module fitting() {
    hex_l = 7;
    body_l = Fitting_projection - fitting_standoff - hex_l - 3;
    translate([0, Pod_width / 2, port_z]) rotate([-90, 0, 0]) {
        translate([0, 0, fitting_standoff - npt_length])
            cylinder(d1 = npt_major - npt_length * npt_taper, d2 = npt_major, h = npt_length);
        translate([0, 0, fitting_standoff]) cylinder(r = hex_corner_r, h = hex_l, $fn = 6);
        translate([0, 0, fitting_standoff + hex_l]) cylinder(d = 0.9 * Fitting_hex, h = body_l);
        translate([0, 0, Fitting_projection - 3]) cylinder(d = 0.85 * Fitting_hex, h = 3);
        translate([0, 0, Fitting_projection - 1]) cylinder(d = tube_d, h = tube_stub + 1);
    }
}

// Flangeless top knob, standing on the pad.
module top_knob() {
    h = Knob_height;
    difference() {
        rotate_extrude() polygon([[knob_bore / 2, 0], [knob_r - 0.5, 0], [knob_r, 0.5],
            [knob_r, h - 1], [knob_r - 1, h], [knob_bore / 2, h]]);
        translate([0, 0, h - min(top_knob_nut_depth, h - 2)])
            cylinder(r = knob_nut_flats / sqrt(3), h = top_knob_nut_depth + eps, $fn = 6);
    }
}

// Bottom knob under the table, with its boss up in the hole.
module bottom_knob() {
    r = bottom_knob_d / 2;
    z_ring = bottom_knob_h;
    z_boss = z_ring + bottom_ring_h;
    z_top = z_boss + bottom_boss_h;
    difference() {
        rotate_extrude() polygon([[knob_bore / 2, 0], [r - 0.5, 0], [r, 0.5], [r, z_ring - 0.5], [r - 0.5, z_ring],
            [bottom_ring_d / 2, z_ring], [bottom_ring_d / 2, z_boss], [bottom_boss_d / 2, z_boss],
            [bottom_boss_d / 2, z_top - 0.5], [bottom_boss_d / 2 - 0.5, z_top], [knob_bore / 2, z_top]]);
        translate([0, 0, -eps]) cylinder(r = knob_nut_flats / sqrt(3), h = bottom_knob_nut_depth + eps, $fn = 6);
    }
}

// A patch of table reaching past everything within reach of its middle, with
// holes on the table's grid through (ox, oy).
module table(ox, oy, reach) {
    span = reach + max(20, Hole_pitch / 4);
    n = ceil(span / Hole_pitch) + 1;
    difference() {
        translate([-span, -span, -Table_thickness]) cube([2 * span, 2 * span, Table_thickness]);
        for (i = [-n - 1:n + 1], j = [-n - 1:n + 1]) {
            g = [ox + i * Hole_pitch, oy + j * Hole_pitch];
            if (max(abs(g[0]), abs(g[1])) + Table_hole_diameter / 2 + 5 <= span)
                translate([g[0], g[1], -Table_thickness - eps]) cylinder(d = Table_hole_diameter, h = Table_thickness + 2 * eps, $fn = 32);
        }
    }
}

// The pod with its cords and fitting, resting on its bottom cord, and the
// work on its top one, the pod's bottom face at pod_z. Each cord sits a hair
// off its groove's floor, and the pod and work a hair above the cords, so that
// their meshes don't touch.
module pod_and_work(pod_z) {
    work_z = pod_z + Pod_thickness + cord_proud + 0.1;
    translate([0, 0, pod_z]) {
        paint(pod_rgb) pod();
        translate([0, 0, -0.5 * explode]) paint(shade(cord_rgb, 1)) cord(Groove_depth - Cord_diameter / 2 - 0.05);
        translate([0, 0, 0.5 * explode]) paint(shade(cord_rgb, 0)) cord(top_groove_floor + Cord_diameter / 2 + 0.05, cord_a * zone_l, cord_b * zone_w, cord_block);
        translate([0, 0.8 * explode, 0]) paint(fitting_rgb) fitting();
    }
    translate([-Work_length / 2, -Work_width / 2, work_z + explode]) paint(work_rgb) cube([Work_length, Work_width, Work_thickness]);
}

// Before the vacuum pulls, on the table, in the middle of a square of holes.
module assembly() {
    translate([0, 0, -explode]) paint(table_rgb) table(Hole_pitch / 2, Hole_pitch / 2, max(Pod_length / 2, fitting_reach));
    pod_and_work(cord_proud + 0.1);
}

// Before the vacuum pulls, on the platform, with the dogs clamping it to the
// table: each rod runs from its bottom knob's nut to its top knob's.
module platform_assembly() {
    bottom_knob_z = -Table_thickness - bottom_knob_h - bottom_ring_h;
    rod_bottom = bottom_knob_z + 1;
    rod_top = knob_top - 1;
    reach = max(Pod_length / 2, fitting_reach, -plat_min[0], -plat_min[1], plat_max[0], plat_max[1]);
    translate([0, 0, -explode]) paint(table_rgb) table(dog_dx, dog_dy, reach);
    paint(platform_rgb) platform();
    translate([0, 0, 0.5 * explode]) pod_and_work(platform_pod_z);
    for (i = [0:1]) {
        p = dogs[i];
        translate([p[0], p[1], Platform_thickness + 0.5 * explode]) paint(shade(top_knob_rgb, i)) top_knob();
        translate([p[0], p[1], rod_bottom + 0.9 * explode]) paint(shade(rod_rgb, i)) cylinder(d = rod_d, h = rod_top - rod_bottom, $fn = 16);
        translate([p[0], p[1], bottom_knob_z - 1.5 * explode]) paint(shade(bottom_knob_rgb, i)) bottom_knob();
    }
}

echo(str("Pod: ", Pod_length, " x ", Pod_width, " x ", Pod_thickness,
    " mm. Print it as modelled, bottom face down, with no supports, to be airtight: extra walls, more concentric top and bottom layers,",
    " a little hotter, slightly over-extruded, with cubic infill. Then seal every surface with two or three coats of polycrylic,",
    " inside the port, duct and hole too, blowing the hole and channels clear after each coat."));
// Where a seal reaches, across the cord's outside, from lo to hi along an
// axis, as text, and what a seal l by w centred at c pulls on and needs.
function side(v, neg, pos) = abs(v) < 0.05 ? "the middle" : str(r1(abs(v)), " mm ", v < 0 ? neg : pos, " the middle");
function span(lo, hi, neg, pos) = str("from ", side(lo, neg, pos), " to ", side(hi, neg, pos));
function block_note(l, w, c) = str(r1(seal_pull(l, w) / 100), " cm2, ", round(seal_pull(l, w) / 100), " N for every 0.1 bar, with a ",
    round(seal_cord(l, w)), " mm cord, and the work must cover at least ", r1(l + Cord_diameter), " x ", r1(w + Cord_diameter),
    " mm: along X ", span(c[0] - (l + Cord_diameter) / 2, c[0] + (l + Cord_diameter) / 2, "left of", "right of"),
    ", and along Y ", span(c[1] - (w + Cord_diameter) / 2, c[1] + (w + Cord_diameter) / 2, "in front of", "behind"));
shown_block = cord_a * cord_b > 1 && (cord_a < Zones_x || cord_b < Zones_y);

echo(str("Seals: cut two ", round(cord_length), " mm lengths of ", Cord_diameter,
    " mm foam cord, one for each face, and join each one's ends with CA glue, cut at 45 degrees",
    ". Each stands ", r2(cord_proud), " mm proud in a ",
    Groove_width, " mm wide groove ", Groove_depth, " mm deep: flat-bottomed in the top face, and in the bottom face with a half-round seat, and a point beyond it that takes the groove to ",
    r2(bottom_groove_depth), " mm, so that it prints without support."));
if (zones > 1) echo(str("Zones: ", Zones_x, " x ", Zones_y, " on the top face, each ", r1(zone_l), " x ", r1(zone_w),
    " mm between the grooves' centre lines. Its cord can go round the whole face, or round any block of whole zones that takes in zone ",
    hole_i + 1, ", ", hole_j + 1, " (along X from the left, along Y from the front), which has the hole. A block of a zones along X and b along Y takes a cord 2 x (",
    r1(zone_l), "a + ", r1(zone_w), "b) - ", r1((8 - 2 * PI) * Seal_bend_radius), " mm long."));
echo(str("Holding: each face pulls on ", r1(seal_area / 100), " cm2 inside its seal, ", round(seal_area / 100),
    " N for every 0.1 bar of vacuum. The work must cover the top seal, at least ", r1(cord_outer_l), " x ", r1(cord_outer_w),
    " mm, and the surface under the bottom seal must be smooth and airtight.",
    zones > 1 ? str(" Round the hole's zone alone, the top face pulls on ", block_note(zone_l, zone_w, zone_centre(hole_i, hole_j)), ".") : "",
    shown_block ? str(" Round the ", cord_a, " x ", cord_b, " zones the assemblies show, it pulls on ",
        block_note(cord_a * zone_l, cord_b * zone_w, cord_block), ".") : ""));
echo(seal_small > hole_gap
    ? str("On an MFT-style top: the bottom seal is wider than the ", hole_gap, " mm between rows of holes, so keep it on a solid part of the top.")
    : str("On an MFT-style top: the bottom seal's ", r1(seal_small), " mm fits in the ", hole_gap,
        " mm between two rows of holes, so the pod can sit anywhere along the gap between them",
        seal_big <= hole_gap ? ", either way round." : str(", with its ", cord_outer_l >= cord_outer_w ? "length" : "width", " along the rows.")));
echo(str("Channel: ", Channel_width, " mm wide, round each face just inside its groove",
    zones > 1 ? " (in the top face, one round each zone, joined to the grooves between the zones by short links)" : "", ": ", r1(top_channel_depth), " mm deep and round-bottomed in the top face, and ",
    r1(bottom_channel_depth), " mm deep in the bottom face, with a point so that it prints without support. ",
    through ? str("A ", Hole_diameter, " mm hole through the pod, on the front of the ", zones > 1 ? "hole's zone's channel" : "channels",
            ", joins the two faces' channels and the duct")
        : str("A ", Hole_diameter, " mm hole runs from the front of the hole's zone's channel down to the duct, and another from the duct down to the back of the bottom face's channel"),
    sink_depth > 0 ? str(through ? ", countersunk " : ", each countersunk ", r1(sink_d), " mm across at ", 2 * sink_angle,
        through ? " degrees in each face" : " degrees in the face it reaches") : "", "."));
echo(str("Port: ", Port_hole, " mm at the back face, tapering to ", r2(Port_hole - Port_depth * npt_taper), " mm, ", Port_depth,
    " mm deep and centred ", r1(port_z), " mm up, midway between the faces' grooves, for a 1/4\" NPT fitting to cut its own thread into, or a 1/4\" NPT tap. A ",
    Duct_diameter, " mm duct runs from it across the pod to the hole."));
echo(hex_corner_r <= hex_room
    ? "Fitting: its hex stays within the pod's thickness, so work can overhang the back too."
    : str("Fitting: its hex stands ", r1(hex_corner_r - hex_room), " mm beyond the ", port_z > Pod_thickness / 2 ? "top" : "bottom",
        " face, so keep work off the back."));
if (platform_view) {
    echo(str("MFT platform: ", r1(plat_max[0] - plat_min[0]), " x ", r1(plat_max[1] - plat_min[1]), " mm, a ", Platform_thickness,
        " mm bed with ", Stop_height, " mm stops at its corners, ", Stop_clearance, " mm clear of the pod. Print it as modelled, underside down,",
        " with no supports. The bottom seal pulls against the bed's top face, so print it solid, with a concentric top surface,",
        " and coat it like the pod."));
    echo(str("Dogs: ", Pitches_x, " pitch(es) along X and ", Pitches_y, " along Y, ", r1(dog_spacing), " mm apart",
        Slot_length > 0 ? str("; dog 2's slot takes ", r1(dog_spacing - Slot_length / 2), " to ", r1(dog_spacing + Slot_length / 2), " mm") : "",
        ". Each clamps ", Table_thickness + Platform_thickness, " mm (table + pad) between its knobs. The knobs come within ",
        r1(min(knob_gap(0), knob_gap(1))), " mm of the pod and stops."));
    echo(str("Knob tops: ", knob_top, " mm above the table, ", Platform_thickness + Pod_thickness - knob_top,
        " mm below the pod's top face once the vacuum pulls it down, so work can overhang them."));
}
echo("PIECES_V1", [
    [hex_color(shade(cord_rgb, 0)), "Top cord"],
    [hex_color(shade(cord_rgb, 1)), "Bottom cord"],
    for (i = [0:1]) each [
        [hex_color(shade(top_knob_rgb, i)), str("Top knob ", i + 1)],
        [hex_color(shade(bottom_knob_rgb, i)), str("Bottom knob ", i + 1)],
        [hex_color(shade(rod_rgb, i)), str("M6 rod ", i + 1)]
    ]
]);

// --- Drawings ---

// Dimensioned drawings for the site's private $misc_drawing pass: the pod
// pulled down onto its MFT platform, its bottom face on the bed, with a sheet
// for each. Witnesses are in millimetres, in that pass's coordinates.
FRONT = [[1, 0, 0], [0, 0, 1], [0, -1, 0]];  // Looking at the front face.
TOP = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];     // Looking down; the back is at the top.
RIGHT = [[0, 1, 0], [0, 0, 1], [1, 0, 0]];   // From +X; the front is at the left.
BELOW = [[1, 0, 0], [0, -1, 0], [0, 0, -1]]; // Looking up at the bottom face; the front is at the top.
function dim(label, a, b, direction, side, tier = 1) = [label, a, b, direction, side, tier];
dz = Platform_thickness;
tz = dz + Pod_thickness;
hl = Pod_length / 2;
hw = Pod_width / 2;
// The section plane sits a hair off the port's centre line, so that it
// doesn't run through the round holes' vertices.
section_x = 0.05;

drawing_views = [
    ["front", "Front", FRONT, [
        dim("Pod length", [-hl, -hw, tz], [hl, -hw, tz], "horizontal", 1),
        dim("Platform length", [plat_min[0], 0, 0], [plat_max[0], 0, 0], "horizontal", -1),
        dim("Pod thickness", [hl, -hw, dz], [hl, -hw, tz], "vertical", 1),
        dim("Overall height", [hl, -hw, 0], [hl, -hw, tz], "vertical", 1, 2),
        dim("Bed", [-hl, -hw, 0], [-hl, -hw, dz], "vertical", -1)]],
    ["top", "Top / the fitting is at the top", TOP, concat([
        dim("Pod width", [hl, -hw, tz], [hl, hw, tz], "vertical", 1),
        dim("Platform width", [0, plat_min[1], 0], [0, plat_max[1], 0], "vertical", -1)],
        dog_dx > 0 ? [dim("Dog spacing", [dogs[0][0], dogs[0][1], dz], [dogs[1][0], dogs[1][1], dz], "horizontal", -1)] : [],
        dog_dy > 0 ? [dim("Dog spacing", [dogs[0][0], dogs[0][1], dz], [dogs[1][0], dogs[1][1], dz], "vertical", 1, 2)] : [])],
    ["right", "Right end", RIGHT, [
        dim("Pod width", [hl, -hw, tz], [hl, hw, tz], "horizontal", 1),
        dim("Port centre", [hl, hw, dz], [hl, hw, dz + port_z], "vertical", 1)]]
];

// The top face's grid lines, the grooves' centre lines between zones.
grid_guides = concat(
    [for (i = [1:1:Zones_x - 1]) [[grid_x(i), -seal_w / 2, tz], [grid_x(i), seal_w / 2, tz]]],
    [for (j = [1:1:Zones_y - 1]) [[-seal_l / 2, grid_y(j), tz], [seal_l / 2, grid_y(j), tz]]]);
// Across the bottom face from its left edge: rim, groove, land and channel.
function across(n) = -hl + [0, Rim_width, Rim_width + Groove_width, Rim_width + Groove_width + Channel_land,
    Rim_width + Groove_width + Channel_land + Channel_width][n];

pod_sheet = ["pod", "Pod", 1, [
    "Print it bottom face down, with no supports, in PETG, ASA or ABS, to be airtight; then coat every surface with polycrylic.",
    str("Grooves ", Groove_width, " wide, their centre lines bending at R", Seal_bend_radius, ": flat-bottomed and ", Groove_depth,
        " deep in the top face; in the bottom face, a half-round seat with a point taking them to ", r2(bottom_groove_depth), "."),
    str("Channels ", Channel_width, " wide, ", Channel_land, " inside the grooves: round-bottomed and ", r1(top_channel_depth),
        " deep in the top face; pointed and ", r1(bottom_channel_depth), " deep in the bottom face."),
    zones > 1 ? str("Top face: ", Zones_x, " x ", Zones_y, " zones, each with its own channel, linked to the grooves between them. Dashed lines are those grooves' centre lines.")
        : "Top face: one channel round the whole face.",
    str("Hole ", Hole_diameter, " on the front of ", zones > 1 ? str("zone ", hole_i + 1, ", ", hole_j + 1, "'s") : "the", " channel",
        through ? ", through the pod" : ", down to the duct; a second drops from the duct to the back of the bottom face's channel",
        sink_depth > 0 ? str(", countersunk ", r1(sink_d), " x ", 2 * sink_angle, " degrees") : "", "."),
    str("Port ", Port_hole, " tapering to ", r2(Port_hole - Port_depth * npt_taper), ", ", Port_depth,
        " deep, for a 1/4\" NPT fitting; a teardrop duct ", Duct_diameter, " across runs from it to the hole.")],
    pod_rgb / 255, [
    ["top", "Top face / the fitting is at the top", TOP, concat([
        dim("Length", [-hl, hw, tz], [hl, hw, tz], "horizontal", 1, 2),
        dim("Width", [hl, -hw, tz], [hl, hw, tz], "vertical", 1, 2),
        dim("Groove centres", [-seal_l / 2, hw, tz], [seal_l / 2, hw, tz], "horizontal", 1),
        dim("Groove centres", [hl, -seal_w / 2, tz], [hl, seal_w / 2, tz], "vertical", 1)],
        Zones_x > 1 ? [dim("Zone pitch", [grid_x(0), -hw, tz], [grid_x(1), -hw, tz], "horizontal", -1)] : [],
        Zones_y > 1 ? [dim("Zone pitch", [-hl, grid_y(0), tz], [-hl, grid_y(1), tz], "vertical", -1)] : [],
        abs(hole_x) > 0.01 ? [dim("Hole", [0, -hw, tz], [hole_x, -hw, tz], "horizontal", -1, 2)] : [],
        [dim("Hole from front", [-hl, -hw, tz], [-hl, hole_y, tz], "vertical", -1, 2)]),
        [], grid_guides],
    ["section", "A-A / On the port's centre line, from the right", RIGHT, [
        dim("Thickness", [section_x, hw, dz], [section_x, hw, tz], "vertical", 1, 2),
        dim("Port centre", [section_x, hw, dz], [section_x, hw, dz + port_z], "vertical", 1),
        dim("Port depth", [section_x, port_end_y, tz], [section_x, hw, tz], "horizontal", 1),
        dim("Top groove", [section_x, -hw, tz - Groove_depth], [section_x, -hw, tz], "vertical", -1),
        dim("Bottom groove", [section_x, -hw, dz], [section_x, -hw, dz + bottom_groove_depth], "vertical", -1, 2)],
        [section_x, [-hw - 2, dz - 2, hw + 2, tz + 2], [],
            [abs(hole_x) < 0.01 ? "The section runs along the duct to the hole." : "The section runs along the duct to where it turns toward the hole."], []]],
    ["bottom", "Bottom face, from below / the fitting is at the bottom", BELOW, concat(
        [for (n = [0:3]) dim(["Rim", "Groove", "Land", "Channel"][n], [across(n), -hw, dz], [across(n + 1), -hw, dz], "horizontal", 1, n + 1)],
        through ? [] : [dim("Drop from back", [hl, drop[1], dz], [hl, hw, dz], "vertical", 1)])]
]];

platform_sheet = ["platform", "MFT platform", 1, [
    "Print it underside down, with no supports, solid, with a concentric top surface; coat the bed's top face like the pod.",
    str("Corner stops ", Stop_wall, " thick and ", Stop_height, " tall, ", Stop_clearance, " clear of the pod and concentric with its corners, with a ",
        stop_lead_in, " lead-in chamfer round their tops."),
    str("Dog holes ", Rod_hole, " for M6 rods", Slot_length > 0 ? str(", dog 2's slotted ", Slot_length, " along the line between the dogs") : "",
        ", in pads ", 2 * pad_r, " across.")],
    platform_rgb / 255, [
    ["top", "Top / the pod's fitting is at the top", TOP, concat([
        dim("Length", [plat_min[0], plat_max[1], dz], [plat_max[0], plat_max[1], dz], "horizontal", 1, 2),
        dim("Width", [plat_max[0], plat_min[1], dz], [plat_max[0], plat_max[1], dz], "vertical", 1, 2),
        dim("Pocket", [-pocket_l / 2, plat_max[1], dz], [pocket_l / 2, plat_max[1], dz], "horizontal", 1),
        dim("Pocket", [plat_max[0], -pocket_w / 2, dz], [plat_max[0], pocket_w / 2, dz], "vertical", 1),
        dim("Stop wall", [-pocket_l / 2 - Stop_wall, plat_min[1], dz], [-pocket_l / 2, plat_min[1], dz], "horizontal", -1)],
        dog_dx > 0 ? [dim("Dog spacing", [dogs[0][0], plat_min[1], 0], [dogs[1][0], plat_min[1], 0], "horizontal", -1, 2)] : [],
        dog_dy > 0 ? [dim("Dog spacing", [plat_min[0], dogs[0][1], 0], [plat_min[0], dogs[1][1], 0], "vertical", -1)] : [],
        [dim("Rod hole", [dogs[0][0] - Rod_hole / 2, plat_min[1], 0], [dogs[0][0] + Rod_hole / 2, plat_min[1], 0], "horizontal", -1, 3)])],
    ["front", "Front", FRONT, [
        dim("Bed", [plat_max[0], 0, 0], [plat_max[0], 0, dz], "vertical", 1),
        dim("Stops", [plat_max[0], 0, dz], [plat_max[0], 0, dz + Stop_height], "vertical", 1, 2)]]
]];

if (drawing_pass) {
    echo("DRAWING_V1", ["mm", drawing_views]);
    echo("PART_DRAWINGS_V1", [pod_sheet, platform_sheet]);
    paint(platform_rgb) platform();
    translate([0, 0, dz]) paint(pod_rgb) pod();
} else if (assembly) assembly();
else if (on_platform) platform_assembly();
else if (View == "platform") paint(platform_rgb) platform();
else paint(pod_rgb) pod();

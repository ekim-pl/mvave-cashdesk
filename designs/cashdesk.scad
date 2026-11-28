// Millimetres. X=case centre, Y=front edge, Z=desk surface.
// Select "pad" or "fm1" for a printable tray at the origin.
part = "assembly"; // [assembly,pad,fm1,pad_bezel,fm1_bezel,pad_accent,fm1_accent,cover,empty,devices,trim,bridge,stop_inserts,height_shims]
tray_color_layer = "all"; // [all,base,upper]
device_layer = "all"; // Used by the web preview to export separate materials.
top_style = "open"; // [open,overlay]
panel_color = "black"; // [black,white]
// Lower base, tray, frame, accent, then the same four FM-1 colors, cover and bridges.
case_colors = ["#26262b","#efe1c8","#efe1c8","#ee9b22","#26262b","#efe1c8","#efe1c8","#ee9b22","#efe1c8","#353740"];

controller = "pad"; // [pad,mixer]
mixer = controller == "mixer";
width = mixer ? 277 : 248;
rear_width = mixer ? 220 : 204; // Width across the rear corner centres plus radii.
depth = mixer ? 275 : 300;
split = depth-118;
gutter_half_width = width/2-24;
radius = 16;
seam_gap = 0.25;
floor = 3.2;
wall = 3.2;
bezel_thickness = 5.2; // Vertical thickness at the sloped joint.
bezel_gap = 0.15;
snap_clearance = 0.35;
snap_width = 8;
snap_thickness = 1.5;
snap_depth = 11; // Below the bezel mating surface.
snap_engagement = 0.6;
cross_snap_x = [-86,-49,-18,18,49,86];
seam_side_width = 72;
seam_clear_width = width-2*seam_side_width;
seam_front_web = 5;
seam_rear_web = 8;
seam_snap_x = [for(side=[-1,1],inset=[28,44,60]) side*(width/2-inset)];
joint_positions_x = [for(side=[-1,1],inset=[17,49]) side*(width/2-inset)];
joint_depth = 7;
joint_height = 26;
joint_clearance = 0.4;
bridge_x = width/2-14;
base_color_height = 7;
clearance = 0.8; // Per side of the controller's projected body envelope.
liner = 1.5; // Nominal thickness of the rigid support shims.
overlay_skin = 1.65;
overlay_drop = overlay_skin+0.45;
panel_drop = top_style=="overlay" ? overlay_drop : 0;
seat_depth = max(liner,0.8);
shim_diameter = 13.1;
face_gap = 0.6; // Radial gap around the factory panel.
open_lip_inset = 0.25;
open_lip_depth = 1.2;
open_lip_radius = 0.2;
fm_foot_height = 2.9;
fm_encoders = [[-67.3,81.3],[-50.1,81.3],[-67.3,64.3],[-50.1,64.3],
               [10.3,81.3],[28.5,81.3],[46.8,81.3],[65,81.3]];
pad_size = mixer ? [256,122,26] : [227,147,26];  // Width, depth, estimated housing thickness (below knobs).
fm_size = [161.5,96.5,22];
// SMC-PAD coordinates scaled from the front cover of the manufacturer's manual.
// Foot centres are estimates from the bottom photograph in FCC exhibit 7060343.
smc_pad_encoders_x = [-95,-65];
smc_pad_pads_x = [-32.5,0.5,33.5,66.5];
smc_pad_rows = [24,57,90,123];
smc_pad_buttons_y = [for(i=[0:9]) 15+13*i];
smc_pad_foot_height = 1.5;
pad_angle = 7;
fm_angle = 15;
pad_front = 11;
fm_front = 12; // Measured from seam.
pad_face_z = 34;
// The actual tray edges meet across the seam gap at the same height.
seam_face_z = pad_face_z+(split-seam_gap/2-pad_front)*tan(pad_angle);
bridge_z = seam_face_z-22;
fm_face_z = seam_face_z+(fm_front-seam_gap/2)*tan(fm_angle);
pad_gutter_y = split-20;
fm_access_x = [-60,10];
fm_access_collar = 3.2;
fm_rear_snaps = [-80,-67,18,39,60,80];
fm_rim_lift_at_seam = 0.12;
fm_rim_gain = (1.2-fm_rim_lift_at_seam)/(118-seam_gap/2);
panel_roundover = 0.65;
groove_width = 1.5;
groove_depth = 1;
// Overlay release slots extend 3.49 mm in from the side.
groove_inset = top_style=="overlay" ? 3.85 : 3.1;
cover_clearance = 0.35;
cover_thickness = 3;
gutter_divider = 5;
cover_ledge = 1.5;
gutter_length = split-5.4-pad_gutter_y;
gutter_section_width = (2*gutter_half_width-2*gutter_divider)/3;
rim_radius = 2.2;
base_radius = 1.4;
gutter_radius = 2.5;
round_steps = 4;
epsilon = 0.03;
$fn = 64;

function projected(size,angle) = size[1]*cos(angle)+size[2]*sin(angle);
function pad_end() = pad_front+projected(pad_size,pad_angle);
function fm_end() = split+fm_front+projected(fm_size,fm_angle);

assert(top_style=="open" || top_style=="overlay");
assert(pad_size[0]+2*clearance < width-14);
assert(pad_end()+clearance < pad_gutter_y);
assert(fm_end()+clearance <= depth-5.5);
assert(pad_face_z-(pad_size[2]+seat_depth+overlay_drop)*cos(pad_angle) > floor);

module rounded(w,d,r) {
    hull() for(x=[-1,1],y=[r,d-r])
        translate([x*(w/2-r),y]) circle(r=r);
}

module outline(inset=0) {
    offset(delta=-inset) hull() for(side=[-1,1]) {
        for(y=[radius,split])
            translate([side*(width/2-radius),y]) circle(r=radius);
        translate([side*(rear_width/2-radius),depth-radius]) circle(r=radius);
    }
}

module footprint(inset,z,h) {
    translate([0,0,z]) linear_extrude(h) outline(inset);
}

module slope(angle,y,z) {
    multmatrix([[1,0,0,0],[0,1,0,0],[0,tan(angle),1,z-y*tan(angle)],[0,0,0,1]])
        children();
}

module clip_tier(rear) {
    y = rear ? split+seam_gap/2 : -epsilon;
    end = rear ? depth+epsilon : split-seam_gap/2;
    intersection() {
        children();
        translate([-width/2-epsilon,y,-epsilon])
            cube([width+2*epsilon,end-y,200]);
    }
}

// Fillet profiles use overlapping thin sections so the flat mating faces stay intact.
module round_profile(r, bottom=false, flare=false, steps=round_steps) {
    for(i=[0:steps-1])
        hull() for(j=[i,i+1]) {
            a=90*j/steps;
            inset=r*(1-cos(a));
            z=r*(sin(a)-1);
            translate([0,0,bottom ? -z : z-epsilon])
                linear_extrude(epsilon) offset(delta=flare ? inset : -inset) children();
        }
}

module tier_outline(rear) {
    y = rear ? split+seam_gap/2 : -epsilon;
    end = rear ? depth+epsilon : split-seam_gap/2;
    intersection() {
        outline();
        translate([-width/2-epsilon,y]) square([width+2*epsilon,end-y]);
    }
}

module outer(angle,front,face) {
    rim = face;
    union() {
        intersection() {
            union() {
                round_profile(base_radius,bottom=true) outline();
                footprint(0,base_radius,140);
            }
            slope(angle,front,rim) translate([-width/2,-epsilon,-150])
                cube([width,depth+2*epsilon,150-rim_radius+epsilon]);
        }
        // Round the perimeter before clipping so the two seam edges stay flush.
        slope(angle,front,rim) round_profile(rim_radius) outline();
    }
}

function device_size(rear) = rear ? fm_size : pad_size;
function reference_size(rear) = rear ? [161.5,96.5] : mixer ? [256,122] : [227,147];
function device_corner(rear) = rear ? 9 : mixer ? 4 : 10;
function support_sites(rear) = rear
    ? [for(x=[-67.8,67.8],y=[14.1,82.6]) [x*fm_size[0]/161.5,y*fm_size[1]/96.5]]
    : mixer
        ? [for(x=[-0.34,0.34],y=[0.22,0.75]) [x*pad_size[0],y*pad_size[1]]]
        : [for(x=[-105,105],y=[10,137]) [x*pad_size[0]/227,y*pad_size[1]/147]];

module device_frame(rear,drop=0) {
    translate([0,tier_front(rear),tier_face(rear)]) rotate([tier_angle(rear),0,0])
        translate([0,0,-drop]) children();
}

module control_scale(rear) {
    size=device_size(rear);
    ref=reference_size(rear);
    scale([size[0]/ref[0],size[1]/ref[1],1]) children();
}

module pocket(rear) {
    size=device_size(rear);
    gap=max(clearance,face_gap);
    device_frame(rear,panel_drop)
        translate([0,-gap,0])
            if(top_style=="open") {
                translate([0,0,-bezel_thickness-3])
                    linear_extrude(bezel_thickness+3-open_lip_depth+epsilon)
                        rounded(size[0]+2*gap,size[1]+2*gap,device_corner(rear)+gap);
                eased_opening(open_lip_depth,open_lip_radius)
                    offset(delta=-open_lip_inset)
                        rounded(size[0]+2*gap,size[1]+2*gap,device_corner(rear)+gap);
            }
            else
                translate([0,0,-bezel_thickness-3])
                    linear_extrude(bezel_thickness+3+epsilon)
                        rounded(size[0]+2*gap,size[1]+2*gap,device_corner(rear)+gap);
    if(top_style=="overlay") device_frame(rear) control_scale(rear) panel_windows(rear);
}

module eased_opening(depth,r=panel_roundover,steps=round_steps) {
    translate([0,0,-depth])
        linear_extrude(depth-r+epsilon) children();
    round_profile(r,flare=true,steps=steps) children();
    translate([0,0,-epsilon/2])
        linear_extrude(2*epsilon) offset(delta=r) children();
}

module panel_window(x,y,w,d,r=1,lip=panel_roundover) {
    translate([x,y-d/2,0])
        eased_opening(panel_drop+0.2,lip)
            let($fn=16) rounded(w,d,r);
}

module encoder_window(x,y,d,r=panel_roundover) {
    // Revolve the same quarter-circle profile as eased_opening.
    translate([x,y,0]) rotate_extrude($fn=48)
        polygon(concat([[0,-panel_drop-0.2],[d/2,-panel_drop-0.2]],
                    [for(i=[0:round_steps]) let(a=90*i/round_steps)
                        [d/2+r*(1-cos(a)),r*(sin(a)-1)-epsilon/2]],
                    [[d/2+r,2*epsilon],[0,2*epsilon]]));
}

module panel_windows(rear) {
    if(rear) {
        for(p=fm_encoders) encoder_window(p[0],p[1],12.4);
        panel_window(0.1,23.6,151,35.6,2);
        panel_window(-19.9,70.1,31.5,31.5,2);
        panel_window(-58.9,50.9,25.5,8.5);
        panel_window(37.8,58.5,64.8,22.8);
    } else if(mixer) {
        for(i=[0:7]) {
            x=(i-3.5)*29;
            encoder_window(x,102,14,r=0.4);
            panel_window(x,83,12,22,lip=0.4);
            panel_window(x,48,16,54,2);
        }
        panel_window(0,13,215,9);
    } else {
        for(x=smc_pad_encoders_x,y=smc_pad_rows) encoder_window(x,y,22);
        panel_window(17,73.5,130,130,2);
        panel_window(96,73.5,15.5,129,2);
    }
}

function pad_support_y(p) = pad_front+p[1]*cos(pad_angle)+pad_size[2]*sin(pad_angle);
// Vertical height of the tilted foot plane at the fixed shim centre.
function pad_foot_z(p,drop) =
    pad_face_z+p[1]*sin(pad_angle)-pad_size[2]*cos(pad_angle)-drop/cos(pad_angle);
function pad_seat_z() = pad_foot_z(support_sites(false)[0],overlay_drop)
    -seat_depth-shim_diameter/2*tan(pad_angle);

module support_seat(recess_extra=0) {
    difference() {
        translate([0,0,-100]) cylinder(d=17,h=100+min(seat_depth,0.9),$fn=32);
        translate([0,0,-recess_extra])
            cylinder(d=13.55,h=seat_depth+epsilon+recess_extra,$fn=32);
    }
}

module supports(rear) {
    size=device_size(rear);
    for(p=support_sites(rear))
        if(rear || mixer)
            device_frame(rear,overlay_drop) translate([p[0],p[1],-size[2]-seat_depth])
                support_seat(epsilon);
        else
            translate([p[0],pad_support_y(p),pad_seat_z()]) support_seat();
}

module pad_shim(p,drop) {
    h = pad_foot_z(p,drop)-pad_seat_z();
    intersection() {
        cylinder(d=shim_diameter,h=h+shim_diameter/2*tan(pad_angle)+epsilon,$fn=32);
        translate([0,0,h]) rotate([pad_angle,0,0])
            translate([-shim_diameter,-shim_diameter,-2*h])
                cube([2*shim_diameter,2*shim_diameter,2*h]);
    }
}

module height_shims() {
    sites = support_sites(false);
    for(style=[0,1],i=[0:7])
        translate([(i%4)*16,(floor(i/4)+2*style)*16,0])
            if(!mixer && i<4)
                pad_shim(sites[i],(1-style)*overlay_drop);
            else
                cylinder(d=shim_diameter,h=seat_depth+style*overlay_drop,$fn=32);
}

// The accent follows the top surface and the outside corner radii.
module accent_band(angle,front,face,rear,cut=true) {
    difference() {
        slope(angle,front,face) difference() {
            footprint(groove_inset,-groove_depth,cut ? groove_depth+epsilon : groove_depth);
            footprint(groove_inset+groove_width,-groove_depth-epsilon,groove_depth+3*epsilon);
        }
        // A shallower groove continues across the thin FM-1 port roof.
        if(rear) intersection() {
            fm_access();
            slope(angle,front,face)
                footprint(0,-groove_depth-epsilon,groove_depth-0.22+epsilon);
        }
    }
}

module cover(assembled=true) {
    top=pad_face_z+(pad_gutter_y-pad_front)*tan(pad_angle);
    if(assembled)
        slope(pad_angle,pad_gutter_y,top)
            for(side=[-1,1]) gutter_section(side) gutter_lid(side);
    else
        rotate([180-pad_angle,0,0]) translate([0,-pad_gutter_y,-top]) cover();
}

module gutter_section(side) {
    translate([side*(gutter_section_width+gutter_divider),pad_gutter_y,0]) children();
}

module gutter_profile() {
    rounded(gutter_section_width,gutter_length,gutter_radius);
}

module cover_plan(side) {
    difference() {
        offset(delta=-cover_clearance) gutter_profile();
        translate([-side*(gutter_section_width/2-cover_clearance),gutter_length/2]) circle(r=2);
    }
}

module gutter_lid(side) {
    difference() {
        union() {
            translate([0,0,-cover_thickness])
                linear_extrude(cover_thickness-0.65+epsilon) cover_plan(side);
            round_profile(0.65) cover_plan(side);
        }
        // Leave room for the catches to flex into the cap during insertion.
        for(y=[cover_ledge+0.1,gutter_length-cover_ledge-2.1])
            translate([-4.6,y,-cover_thickness-epsilon])
                cube([9.2,2,cover_thickness-1.2+epsilon]);
    }
    cover_catch();
    translate([0,gutter_length,0]) mirror([0,1,0]) cover_catch();
}

module cover_catch() {
    shoulder = -bezel_thickness-bezel_gap-0.3;
    tip = shoulder-1.6;
    root = -1.2+epsilon;
    rotate([90,0,90]) linear_extrude(8,center=true)
        polygon([[cover_ledge+0.2,root],[cover_ledge+1.15,root],
                 [cover_ledge+1.15,tip],[cover_ledge+0.2,tip],
                 [cover_ledge-0.35,shoulder-0.35],[cover_ledge-0.35,shoulder],
                 [cover_ledge+0.2,shoulder]]);
}

module fm_access(roof=false) {
    // Size the shared tray and frame cut for the lower overlay seating height.
    for(x=fm_rear_snaps)
        assert(x+snap_width/2+snap_clearance < fm_access_x[0] ||
               x-snap_width/2-snap_clearance > fm_access_x[1]);
    bottom = -max(22,fm_size[2]);
    top = roof ? overlay_drop-panel_drop-1 : 75;
    device_frame(true,overlay_drop)
        translate([fm_access_x[0],fm_size[1]-1.5,bottom])
            cube([fm_access_x[1]-fm_access_x[0],depth-tier_front(true)-fm_size[1]+40,top-bottom]);
}

module fm_port_collar() {
    start = fm_size[1]+clearance;
    bottom = -max(22,fm_size[2])-fm_access_collar;
    device_frame(true,overlay_drop)
        translate([fm_access_x[0]-fm_access_collar,start,bottom])
            cube([fm_access_x[1]-fm_access_x[0]+2*fm_access_collar,
                  depth-tier_front(true)-start+40,-bottom+overlay_drop]);
}

module pad_cable_opening() {
    // Rear plug bay and rounded cover seat.
    difference() {
        translate([0,pad_end()-5,floor]) linear_extrude(110)
            rounded(2*(gutter_half_width-5),split-pad_end()-0.4,gutter_radius);
        seam_side_webs();
        bridge_piers(false,inner_only=true);
    }
    slope(pad_angle,pad_front,pad_face_z)
        translate([0,pad_gutter_y,-cover_thickness-epsilon])
            linear_extrude(110) rounded(2*gutter_half_width,split-5.4-pad_gutter_y,gutter_radius);
}

function tier_angle(rear) = rear ? fm_angle : pad_angle;
function tier_front(rear) = rear ? split+fm_front : pad_front;
function tier_face(rear) = rear ? fm_face_z : pad_face_z;
// X is outward from the straight side wall, Y follows it, Z is vertical.
module snap_sites(rear,edge="all") {
    turn = rear ? atan((width-rear_width)/2/(depth-radius-split)) : 0;
    side_y = rear ? [split+17,split+40,split+64,split+87] : [29,59,89,119];
    if(edge=="all")
        for(side=[-1,1],y=side_y) {
            x = width/2-radius+radius/cos(turn)-(y-split)*tan(turn);
            scale([side,1,1]) translate([x,y,0]) rotate([0,0,turn]) children();
        }
    if(edge=="all") {
        for(x=rear ? seam_snap_x : cross_snap_x)
            translate([x,rear ? split+seam_gap/2 : 0,0]) rotate([0,0,-90]) children();
        if(!rear) for(x=seam_snap_x)
            translate([x,split-seam_gap/2,0]) rotate([0,0,90]) children();
    }
    if(rear && edge=="rear") for(x=fm_rear_snaps)
        translate([x,depth,0]) rotate([0,0,90]) children();
}

module snap_layout(rear,edge="all") {
    slope(tier_angle(rear),tier_front(rear),tier_face(rear)-bezel_thickness)
        snap_sites(rear,edge) children();
}

module snap_tab(thickness) {
    inner = -wall-snap_clearance-thickness;
    outer = -wall-snap_clearance;
    // The barb's ramp cams inward during insertion. The square shoulder retains the frame.
    translate([0,snap_width/2,0]) rotate([90,0,0]) linear_extrude(snap_width)
        polygon([[inner,epsilon],[inner,-snap_depth],[outer,-snap_depth],
                 [-wall+snap_engagement,-snap_depth+2.4],[-wall+snap_engagement,-snap_depth+3.4],
                 [outer,-snap_depth+3.4],[outer,epsilon]]);
}

module bezel_snaps(rear) {
    snap_layout(rear) snap_tab(snap_thickness);
    if(rear) snap_layout(rear,"rear") snap_tab(1.2);
}

module snap_socket() {
    translate([-wall-1.2,-snap_width/2-snap_clearance,-snap_depth-epsilon])
        cube([1.95,snap_width+2*snap_clearance,4]);
}

module overlay_release(rear,panel=false) {
    snap_layout(rear) release_slot(panel);
    if(rear) snap_layout(rear,"rear") release_slot(panel);
}

module release_slot(panel) {
    x=-wall-snap_clearance+0.06;
    if(panel)
        translate([x+0.825,-1.65,bezel_thickness])
            eased_opening(bezel_thickness+epsilon,0.2,steps=2)
                let($fn=12) rounded(1.65,3.3,0.3);
    else
        translate([x,-1.65,-8.2])
            cube([1.65,3.3,8.2+bezel_thickness+epsilon]);
}

module snap_sockets(rear) {
    snap_layout(rear) snap_socket();
    if(rear) snap_layout(rear,"rear") snap_socket();
    overlay_release(rear);
}

// Both horizontal stop faces sit at the floor height when the trays are level.
module dovetail_profile(extra=0) {
    offset(delta=extra)
        polygon([[-4,-5],[4,-5],[4,0],[7,joint_depth],[-7,joint_depth],[-4,0]]);
}

module dovetail_keys() {
    for(x=joint_positions_x)
        translate([x,split,floor]) linear_extrude(joint_height-floor) dovetail_profile();
}

module dovetail_sockets() {
    for(x=joint_positions_x)
        translate([x,split,floor]) linear_extrude(140) dovetail_profile(joint_clearance);
}

module bridge_sites(inner=false) {
    for(side=[-1,1])
        translate([side*(inner ? width/2-49 : bridge_x),split,bridge_z-(inner ? 2 : 0)])
            children();
}

module bridge_piers(rear,inner_only=false) {
    for(inner=inner_only ? [true] : [false,true]) bridge_sites(inner) {
        y=rear ? 0 : -15;
        base=floor-bridge_z+(inner ? 2 : 0)-epsilon;
        top=!rear && inner ? 9.5 : 18;
        translate([-8.5,y,base])
            cube([17,15,top-base]);
        hull() {
            translate([-13,y+10,base]) cube([23,4,1]);
            translate([-8,y+10,4]) cube([16,4,3]);
        }
    }
}

module bridge_clip() {
    difference() {
        translate([-7,-13,9.8]) cube([14,26,4.2]);
        translate([6,7,9.7]) cube([1.2,6,4.5]);
    }
    for(y=[-12,8]) translate([-5,y,1]) cube([7,4,9]);
    translate([0,12.4,0]) rotate([90,0,0]) linear_extrude(5)
        polygon([[4,10.5],[5.6,10.5],[5.6,4.4],[6.35,4.4],
                 [6.35,3.5],[5.6,2.1],[4,2.1]]);
}

module bridge_sockets(rear) {
    for(inner=[false,true]) bridge_sites(inner) {
        y=rear ? 8 : -12;
        translate([-5.26,y-0.26,0.75]) cube([7.52,4.52,60]);
        // A broad seat near the seam clears just the load-bearing head.
        translate([-7.28,-13.3,9.5]) cube([14.56,26.6,60]);
        if(rear) {
            translate([3.1,7.15,1.8]) cube([2.8,5.5,60]);
            translate([5.8,7.15,2.5]) cube([0.85,5.5,2.2]);
            translate([5.9,7.0,7.6]) cube([3,6,60]);
        }
    }
}

module print_bridges() {
    for(y=[0:30:90]) translate([0,y,7]) rotate([0,90,0]) bridge_clip();
}

module seam_side_webs() {
    for(side=[-1,1]) scale([side,1,1])
        translate([seam_clear_width/2,split-seam_front_web,0])
            cube([seam_side_width+epsilon,seam_front_web+seam_rear_web+epsilon,150]);
}

module seam_opening() {
    translate([-seam_clear_width/2,split-seam_rear_web,floor])
        cube([seam_clear_width,2*seam_rear_web+epsilon,140]);
}

module tier_space(rear,above) {
    slope(tier_angle(rear),tier_front(rear),tier_face(rear))
        translate([-width,-1,above ? -bezel_thickness : -150])
            cube([2*width,depth+2,above ? 150 : 150-bezel_thickness-bezel_gap]);
}

module bezel_cable_seat(angle,front,face) {
    slope(angle,front,face)
        for(side=[-1,1]) gutter_section(side) {
            eased_opening(cover_thickness+epsilon) gutter_profile();
            translate([0,0,-bezel_thickness-epsilon])
                linear_extrude(bezel_thickness-cover_thickness+2*epsilon)
                    offset(delta=-cover_ledge) gutter_profile();
        }
}

// Locators mount to the tray so bezel removal cannot shift their adjustment.
module stop_sites(rear,back=false) {
    size=device_size(rear);
    gap=max(clearance,face_gap);
    device_frame(rear) {
        if(back)
            for(side=[-1,1])
                scale([side,1,1])
                    translate([size[0]*0.43,size[1]+gap,0]) rotate([0,0,90]) children();
        else {
            for(side=[-1,1], y=[0.22,0.74])
                translate([side*(size[0]/2+gap),size[1]*y,0])
                    rotate([0,0,side<0 ? 180 : 0]) children();
            for(x=[-0.30,0.30])
                translate([size[0]*x,-gap,0]) rotate([0,0,-90]) children();
        }
    }
}

module stop_key_profile(extra=0) {
    offset(delta=extra) polygon([[-epsilon,-2],[2.8,-3.3],[2.8,3.3],[-epsilon,2]]);
}

module stop_socket(back=false) {
    top=-5.8;
    difference() {
        union() {
            translate([0,-5,top-100]) cube([4.8,10,100]);
            // Each rear stop ties into its adjacent wall above the plugs.
            if(back) translate([0,-55,top-3.5]) cube([4.8,55,3.5]);
        }
        translate([0,0,top-6.5]) linear_extrude(7) stop_key_profile(0.18);
    }
}

module stop_insert(reach) {
    union() {
        linear_extrude(6.3) stop_key_profile();
        translate([-reach/2,0,0]) control_key(0,0,reach+0.24,8,6.3,0.12);
        // Small crush rib retains the key in the slot during disassembly.
        translate([2.77,-0.6,0.35]) cube([0.23,1.2,5.5]);
    }
}

module stop_inserts() {
    gap=max(clearance,face_gap);
    // Columns yield approximately 0.45, 0.25 and 0.10 mm per-side residual play.
    for(column=[0:2],row=[0:15])
        translate([column*11,row*10,0]) stop_insert(gap-[0.45,0.25,0.10][column]);
}

// Stretch the upper skin above a plane that diverges toward the rear.
module reinforce_fm_bezel() {
    y = split+seam_gap/2;
    z = fm_face_z+(y-tier_front(true))*tan(fm_angle)-fm_rim_lift_at_seam;
    angle = atan(tan(fm_angle)-fm_rim_gain);
    slope(angle,y,z) render() union() {
        difference() {
            slope(-angle,y,-z) children();
            translate([-width,0,0]) cube([2*width,depth+epsilon,30]);
        }
        scale([1,1,2]) intersection() {
            slope(-angle,y,-z) children();
            translate([-width,0,0]) cube([2*width,depth+epsilon,30]);
        }
    }
}

module bezel(rear,assembled=true,trim=false) {
    angle = tier_angle(rear);
    front = tier_front(rear);
    face = tier_face(rear);
    if(!assembled) {
        rise = rear ? fm_rim_gain : 0;
        print_angle = atan(tan(angle)+rise);
        print_face = face+(rear ? fm_rim_lift_at_seam+rise*(front-split-seam_gap/2) : 0);
        rotate([180-print_angle,0,0]) translate([0,-front,-print_face]) bezel(rear,trim=trim);
    }
    else if(rear) reinforce_fm_bezel() bezel_shell(rear,trim);
    else bezel_shell(rear,trim);
}

module bezel_shell(rear,trim) {
    angle = tier_angle(rear);
    front = tier_front(rear);
    face = tier_face(rear);
    union() {
        clip_tier(rear) difference() {
            intersection() {
                outer(angle,front,face);
                tier_space(rear,true);
                if(trim) accent_band(angle,front,face,rear,false);
            }
            if(!trim) pocket(rear);
            if(!trim) accent_band(angle,front,face,rear);
            if(top_style=="overlay") overlay_release(rear,panel=true);
            if(rear) fm_access(roof=true);
            else bezel_cable_seat(angle,front,face);
        }
        if(!trim) bezel_snaps(rear);
    }
}

module hollow_core(rear) {
    translate([0,0,floor]) linear_extrude(140) difference() {
        offset(delta=-wall) tier_outline(rear);
        // Leave full-depth material around each stopped dovetail channel.
        for(x=joint_positions_x)
            translate([x-10,split-11]) square([20,22]);
        projection(cut=true) seam_side_webs();
    }
}

module tray_body(rear) {
    angle = tier_angle(rear);
    front = tier_front(rear);
    face = tier_face(rear);
    clip_tier(rear) union() {
        difference() {
            intersection() {
                union() {
                    difference() {
                        outer(angle,front,face);
                        hollow_core(rear);
                    }
                    supports(rear);
                    stop_sites(rear) stop_socket();
                    bridge_piers(rear);
                    if(rear) fm_port_collar();
                }
                tier_space(rear,false);
                outer(angle,front,face);
            }
            snap_sockets(rear);
            bridge_sockets(rear);
            seam_opening();
            if(rear) dovetail_sockets();
            if(rear) fm_access();
            else pad_cable_opening();
        }
        intersection() {
            outer(angle,front,face);
            tier_space(rear,false);
            stop_sites(rear,back=true) stop_socket(back=true);
        }
    }
}

module tray(rear) {
    tray_body(rear);
    if(!rear) dovetail_keys();
}

module device_material(layer, paint) {
    if(device_layer=="all" || device_layer==layer) color(paint) children();
}

module control_key(x,y,w,d,h,r=1,z=0) {
    translate([x,y-d/2,z]) linear_extrude(h) let($fn=24) rounded(w,d,r);
}

module encoder(x,y,d,h) {
    translate([x,y,0]) {
        device_material("controls","#171921") {
            cylinder(d=d+0.8,h=0.8,$fn=32);
            translate([0,0,0.7]) linear_extrude(h-0.7,scale=(d-0.8)/d)
                polygon([for(a=[0:7.5:352.5])
                    let(r=d/2-(a%15==0 ? 0 : 0.36)) [r*cos(a),r*sin(a)]]);
        }
        device_material("light","#c9cdd4")
            control_key(0,-d/4,0.8,d/3,0.16,0.3,h-0.02);
    }
}

module fm1_controls() {
    // Factory control positions from the fm1-case360 reference profile.
    for(p=fm_encoders)
        encoder(p[0],p[1],8.1,7);
    device_material("controls","#171921") {
        control_key(-19.9,70.1,31,31,0.45,2);
        for(i=[0.5,1.5,2.5,4.5,5.5,7.5,8.5,9.5,11.5,12.5,14.5])
            control_key(0.1+(i-7.5)*149.8/16.3,32.14,7.5,14,1.6,3.4);
        for(row=[0:1],i=[0:5])
            control_key(37.8+(i-2.5)*10.8,58.5+(row-0.5)*11.4,8.6,8.5,1.4);
        for(x=[-65.175,-52.625]) control_key(x,50.9,10,6,1.4);
    }
    device_material("light","#c9cdd4")
        for(i=[0:15]) control_key(0.1+(i-7.5)*149.8/16.3,15.06,7.5,14,1.4,3.4);
    device_material("glass","#628291")
        control_key(-19.9,70.1,28.1,28.1,0.17,1,0.44);
}

module mixer_controls() {
    for(channel=[0:7]) {
        x = (channel-3.5)*29;
        encoder(x,102,12,8);
        device_material("controls","#171921") {
            control_key(x,48,2.1,45,0.16,1);
            for(y=[74:6:92]) control_key(x,y,10,4,1.3);
        }
        device_material("light","#c9cdd4") {
            for(y=[29:5:69]) control_key(x+4.4,y,2.2,0.6,0.11,0.25);
            control_key(x,42+(channel%4)*4,13,8,3.2,1.5,0.18);
        }
    }
    device_material("controls","#171921")
        for(i=[0:10]) control_key((i-5)*20,13,12,6,1.5);
}

module pad_controls() {
    for(x=smc_pad_encoders_x,y=smc_pad_rows) encoder(x,y,17,12);
    device_material("controls","#171921") {
        for(x=smc_pad_pads_x,y=smc_pad_rows)
            control_key(x,y,29,29,0.55,1.6);
        for(y=smc_pad_buttons_y) control_key(96,y,11.5,9.5,1.7,1);
    }
    device_material("light","#c9cdd4")
        for(x=smc_pad_pads_x,y=smc_pad_rows)
            control_key(x,y,27.8,27.8,1.8,1.2,0.54);
    device_material("glass","#628291")
        for(y=smc_pad_buttons_y) control_key(96,y,4,0.9,0.15,0.4,1.69);
}

module device_face(size,angle,front,face,rear) {
    reference = reference_size(rear);
    corner = device_corner(rear);
    foot_height = rear ? fm_foot_height : mixer ? 0 : smc_pad_foot_height;
    body = size[2]-foot_height;
    translate([0,front,face]) rotate([angle,0,0]) translate([0,0,-panel_drop]) {
        device_material("body",panel_color=="white" ? "#eaebed" : "#353740") {
            translate([0,0,-body]) linear_extrude(body-1)
                rounded(size[0],size[1],corner);
            hull() {
                translate([0,0,-1.01]) linear_extrude(0.02)
                    rounded(size[0],size[1],corner);
                translate([0,0,-0.02]) linear_extrude(0.02)
                    offset(delta=-0.65) rounded(size[0],size[1],corner);
            }
        }
        if(foot_height>0) device_material("controls","#171921")
            for(p=support_sites(rear)) translate([p[0],p[1],-size[2]])
                cylinder(d=12,h=foot_height,$fn=24);
        scale([size[0]/reference[0],size[1]/reference[1],1]) {
            if(rear) fm1_controls();
            else if(mixer) mixer_controls();
            else pad_controls();
        }
    }
}

module preview_devices() {
    device_face(pad_size,pad_angle,pad_front,pad_face_z,false);
    device_face(fm_size,fm_angle,split+fm_front,fm_face_z,true);
}

module preview_tray(rear) {
    paint = rear ? 4 : 0;
    color(case_colors[paint]) intersection() {
        tray(rear);
        translate([-width/2,-1,0]) cube([width,depth+2,base_color_height]);
    }
    color(case_colors[paint+1]) difference() {
        tray(rear);
        translate([-width/2,-1,-epsilon]) cube([width,depth+2,base_color_height+epsilon]);
    }
    color(case_colors[paint+2]) bezel(rear);
    color(case_colors[paint+3]) bezel(rear,trim=true);
}

module printable_tray(rear) {
    translate([0,rear ? -split-seam_gap/2 : 0,0])
        if(tray_color_layer=="all") tray(rear);
        else intersection() {
            tray(rear);
            bottom = tray_color_layer=="base";
            translate([-width/2-epsilon,-epsilon,bottom ? -epsilon : base_color_height])
                cube([width+2*epsilon,depth+2*epsilon,bottom ? base_color_height+epsilon : 150]);
        }
}

echo(footprint_mm=[width,depth], angles=[pad_angle,fm_angle],
     pad_opening=[pad_size[0]+2*clearance,projected(pad_size,pad_angle)+2*clearance],
     fm_opening=[fm_size[0]+2*clearance,projected(fm_size,fm_angle)+2*clearance]);

if(part=="pad") printable_tray(false);
else if(part=="fm1") printable_tray(true);
else if(part=="pad_bezel") bezel(false,false);
else if(part=="fm1_bezel") bezel(true,false);
else if(part=="pad_accent") bezel(false,false,true);
else if(part=="fm1_accent") bezel(true,false,true);
else if(part=="cover") cover(false);
else if(part=="devices") preview_devices();
else if(part=="trim") for(rear=[false,true]) bezel(rear,trim=true);
else if(part=="bridge") print_bridges();
else if(part=="stop_inserts") stop_inserts();
else if(part=="height_shims") height_shims();
else {
    assert(part=="assembly" || part=="empty");
    preview_tray(false);
    preview_tray(true);
    if(part=="assembly") {
        color(case_colors[8]) cover();
        preview_devices();
        color(case_colors[9]) for(inner=[false,true]) bridge_sites(inner) bridge_clip();
    }
}

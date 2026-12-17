/* 16-inch MacBook Pro Liquid Retina XDR (M5 Pro / M5 Max)
   Designed for the Bambu Lab H3C. White PETG HF and black 75A TPU.
   Dimensions in mm. Open the Customizer to choose a view or export a part.
   Select a port and a part in the Customizer. Use the H3C project for bed placement. */

/* [Display and orientation] */
part = "assembled"; // [assembled, exploded, installed, main_petg, main_tpu, base_petg, base_tpu, keeper_petg, keeper_tpu, cap_petg, cap_tpu]
// Which end holds the plug when looking directly at the outside of the cabinet?
// With the lid facing you, this is also the side of the laptop used for USB-C.
dock_end = "left"; // [right, left]
// Preview only. Shift the laptop toward the open end.
slide_out = 0; // [0:2:380]
show_cabinet = true;

/* [Laptop and padding] */
mac_width = 355.7;
mac_depth = 248.1;
mac_thickness = 16.8;
// Cabinet face to the nominal inside face of the laptop.
finger_gap = 24;
// Total loose fit across the two padded guide faces.
channel_clearance = 1.2;
// Total allowance across the opposed high guides after adding the side liners.
upper_clearance = 0.8;
side_liner = 0.8;
floor_liner = 1;
stop_liner = 1.2;

/* [Hinge keeper] */
// Approximate run from MagSafe-side corner to the hinge feature in the ruler photo.
// Confirm the location of the first actual vent on the laptop.
hinge_solid_run = 35;
// Greatest permitted overlap along the width of the hinge.
keeper_reach = 32;
vent_margin = 3;
// Vertical play between the seated top edge and the soft flat of the keeper.
keeper_play = 0.10;
// Axial travel and rise of the TPU receiving ramp, measured at its centerline.
keeper_ramp_run = 17.4;
keeper_ramp_rise = 6.4;

/* [USB-C port and cable, measure before printing] */
// Select whichever left-side USB-C port is free. The integral socket is printed at the selected height.
usb_port = "frontward"; // [frontward, hingeward]
// Front edge to the frontward left port, estimated from Apple's side image.
port_from_front = 180;
// Center-to-center spacing of the two left ports, estimated from Apple's side image.
port_spacing = 14.5;
// Inner laptop face (bottom case with lid outward) to port center, across its thickness.
port_from_inner = 8.3;
// Cable overmold dimensions, with the connector rotated as installed.
plug_body_y = 7.0; // measured narrow face
plug_body_z = 12.6; // measured broad face
// Axial length from the plug shoulder to the narrow boot at its rear.
plug_body_length = 27.6; // measured between rear boot shoulder and front overmold face
// Typical values for visualization. Measure the actual relaxed plug and boot.
plug_metal_length = 6.7;
// Finished side of Mac to cable overmold shoulder with the plug fully seated.
shoulder_gap = 0.6;
// Diameter of the cable or narrow boot immediately behind the captured overmold.
cable_stem = 5.4;
// Rectangular ribbed iVANKY strain relief and black braided cable diameter.
boot_length = 16.0;
cord_diameter = 4.8;
// Diametral squeeze on the TPU boot clip. Tune on the cable fit sample.
boot_squeeze = 0.3;
// Ribbed iVANKY boot is wider where it meets the plug, then tapers toward the braid.
boot_width_y = 6.5;
boot_height_z = 7.5;
// Two 2.5 mm cable ties wrap across the fixed rectangular plug body.
tie_width_x = 2.9;

/* [Hidden] */
$fn = 40;
eps = 0.02;
inner = finger_gap - side_liner - channel_clearance / 2;
outer = finger_gap + mac_thickness + side_liner + channel_clearance / 2;
shoe_floor = -floor_liner;
shoe_bottom = -16;
upper_y_in=finger_gap-side_liner-upper_clearance/2;
upper_y_out=finger_gap+mac_thickness+side_liner+upper_clearance/2;
rear_seat = 44;
front_seat = 270;
front_screw = 253;
seat_pad_thickness = floor_liner - 0.2;
port_y = finger_gap + port_from_inner;
port_z = port_from_front + (usb_port == "hingeward" ? port_spacing : 0);
// Socket axes: X is cable length, Y case thickness, Z laptop side height.
socket_front = -shoulder_gap;
socket_rear = socket_front - plug_body_length;
socket_floor = -plug_body_z/2 - 2.4;
socket_width = plug_body_y + 5.2;

stop_y = finger_gap + mac_thickness / 2;

assert(mac_width>265 && mac_depth>port_from_front+53,
       "Check the chassis dimensions or the selected port offset.");
assert(finger_gap >= 22 && mac_thickness > 8 && channel_clearance > 0,
       "Check the wall gap, laptop thickness and guide clearance.");
assert(upper_clearance > 0 && upper_clearance <= 2 && side_liner > 0.2 && floor_liner >= 0.8,
       "Check the padded upper guide width and floor liners.");
assert(port_z > 85 && port_from_inner > 0 && port_from_inner < mac_thickness,
       "Measure the selected port from the front and inner faces.");
assert(port_spacing >= 12 && port_spacing <= 22,
       "Check the distance between the two adjacent ports.");
module box(x0, x1, y0, y1, z0, z1) {
    translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);
}

module hole_y(x, y, z, diameter, length) {
    translate([x, y, z]) rotate([-90, 0, 0]) cylinder(d = diameter, h = length);
}

// A polygon in the vertical XZ plane, extruded toward the cabinet.
module xz_plate(y_far, thickness) {
    translate([0, y_far, 0]) rotate([90, 0, 0]) linear_extrude(thickness) children();
}

// The two sides and the return share one sweep and one rounded section. A station
// stores its center, planar cross-section normal, half breadth and half height.
rail_half = 3.9;
rail_corner = 2.6;
y_inside = upper_y_in-rail_half;
y_outside = upper_y_out+rail_half;
rail_mid=(y_inside+y_outside)/2;
bend_r=(y_outside-y_inside)/2;
// The two rails meet the cable pocket at their own height. Their return dips
// beneath the cable so the overmold can be pressed straight in from above.
rail_top=port_z-3.5;
stop_center_z=port_from_front-15;

function bez(a,b,c,d,t)=a*pow(1-t,3)+3*b*t*pow(1-t,2)+3*c*t*t*(1-t)+d*t*t*t;
function main_line(t)=bez([-9,rail_top],[19,rail_top],[112,78],[157,31],t);
function toe_line(t)=bez([157,31],[177,10.1],[219,-8],[front_seat,-8],t);
function clearance(t)=2.8*pow(max(0,(t-.73)/.27),2);
function rail_station(p,y,s,zr,w=rail_half)=[p[0],y,p[1],0,s,w,zr];
function straight(t,s)=rail_station(main_line(t),(s<0?y_inside:y_outside)+s*clearance(t),s,9.3-2.8*t);
function toe(t,s)=rail_station(toe_line(t),(s<0?y_inside:y_outside)+s*2.8,s,6.5+1.5*t);
function turn(a)=let(dip=pow(sin(a),2))
    [-9-bend_r*sin(a),rail_mid-bend_r*cos(a),rail_top-10*dip,
     -sin(a),-cos(a),rail_half+1.3*dip,9.3-2.8*dip];
function rail_path()=concat(
    [for(i=[12:-1:0]) toe(i/12,-1)],
    [for(i=[23:-1:0]) straight(i/24,-1)],
    [for(i=[1:23]) turn(180*i/24)],
    [for(i=[0:24]) straight(i/24,1)],
    [for(i=[1:12]) toe(i/12,1)]);
// Rounded rectangle with a flat guide land between its corner radii.
function section(st)=let(r=min(rail_corner,st[5]-.25))
    [for(k=[0:3],j=[0:4]) let(a=90*k+90*j/4,u=(k==0 || k==3 ? 1:-1)*(st[5]-r)+r*cos(a),
        h=(k<2 ? 1:-1)*(st[6]-r)+r*sin(a))
        [st[0]+u*st[3],st[1]+u*st[4],st[2]+h]];
module ribbon() {
    stations=rail_path();
    n=20; m=len(stations);
    // Normals turn with the sweep, so it remains watertight through the hairpin.
    loops=concat([[for(j=[n-1:-1:0]) j]],
            [for(i=[0:m-2],j=[0:n-1]) each
                [[i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n],
                 [i*n+j,(i+1)*n+(j+1)%n,(i+1)*n+j]]],
            [[for(j=[0:n-1]) (m-1)*n+j]]);
    polyhedron(points=[for(st=stations) each section(st)],
        faces=[for(f=loops) [for(j=[len(f)-1:-1:0]) f[j]]],convexity=12);
}

// Convex lofts between small rounded transverse sections blend the seats, cabinet
// fastener lands and load-bearing webs. XZ profiles are measured at each Y station.
module section_y(x,y,z,w,h,r=2) {
    xz_plate(y+0.12,0.24) translate([x,z]) rounded_profile(w,h,min(r,min(w,h)/2-0.01));
}
module span(a,b) { hull(){section_y(a[0],a[1],a[2],a[3],a[4],a[5]);
                           section_y(b[0],b[1],b[2],b[3],b[4],b[5]);} }
module loft(stations) {for(i=[0:len(stations)-2]) span(stations[i],stations[i+1]);}
module shelf(x, screw_x) {
    // Tall where it meets the panel, deep in bending, then thin beneath the Mac.
    loft([[screw_x,.12,8,23,48,8],[screw_x,5.4,8,23,48,8],
          [screw_x+.55*(x-screw_x),5.4+.55*(upper_y_in-3-5.4),-6,25,20,5],[x,upper_y_in-3,-8,32,14,4],
          [x,y_outside+5,-8,32,14,4]]);
    // Only the two short noses can touch the bottom edge before the diagonal guides engage.
    for(s=[-1,1]) {
        y=s<0?inner:outer;
        hull() {
            section_y(x,y+s*3.1,-3,31,9,3);
            section_y(x,y+s*3.1,5,21,11,4);
            section_y(x,y+s*.20,3.8,21,9,3);
        }
    }
}
// Centered guide. Coordinates are before the left-hand mirror.
// A single 12 mm wide UHMW strip spans both floor pads and the running land.
slide_center_y = stop_y;
slide_tongue_z = -9.2;
slide_tongue_y = slide_center_y;
slide_top_nominal = -.32;
slide_bottom = shoe_bottom;
slide_bearing_half = 6.35;
slide_guard_inner = mac_thickness/2 + 1.0;
slide_guard_outer = slide_guard_inner + 1.75;

// Right half of a transverse section, from sole to crown. The middle web stays
// narrow until the self-supporting flanks open out below the guide shoulders.
function slide_half(hw,top,lip) = let(
    crown=slide_bearing_half, r=slide_guard_outer-slide_bearing_half,
    span=hw-crown,
    remap=function(d) crown+span*(d-crown)/r)
    [[3.65,slide_bottom],[4.10,slide_bottom+.15],[4.35,slide_bottom+.52],
     [4.35,-10.0],[hw-.32,-10+hw-.32-4.35],[hw-.05,-9.6+hw-.32-4.35],
     [hw,-9.30+hw-.32-4.35],[hw,lip-.38],[hw-.10,lip-.13],[hw-.37,lip],
     [remap(slide_guard_inner+.83),lip],[remap(slide_guard_inner+.44),lip-.16],
     [remap(slide_guard_inner),min(top-.20,lip-.60)],
     [remap(slide_guard_inner-.38),top-.55],[crown+.68,top-.55],
     [crown+.33,top-.35],[crown+.16,top-.08],[crown,top]];
function slide_ring(x,hw,top,lip) = let(h=slide_half(hw,top,lip))
    concat([for(p=h) [x,slide_center_y+p[0],p[1]]],
           [for(i=[len(h)-1:-1:0]) [x,slide_center_y-h[i][0],h[i][1]]]);
module swept_track(stations) {
    rings=[for(s=stations)slide_ring(s[0],s[1],s[2],s[3])];
    n=len(rings[0]);m=len(rings);
    faces=concat([[for(j=[0:n-1])j]],
      [for(i=[0:m-2],j=[0:n-1])each
        [[i*n+j,(i+1)*n+j,(i+1)*n+(j+1)%n],
         [i*n+j,(i+1)*n+(j+1)%n,i*n+(j+1)%n]]],
      [[for(j=[n-1:-1:0])(m-1)*n+j]]);
    polyhedron(points=[for(r=rings)each r],faces=faces,convexity=12);
}

module slide_rail() {
    a=rear_seat+14; b=front_seat-16;
    swept_track([[a-6,9,-.35,-.85],[a+.15,9,-.25,-.85],
                 [a+4,10.3,slide_top_nominal,-.68],
                 [a+11,slide_guard_outer,slide_top_nominal,.16],
                 [a+16,slide_guard_outer,slide_top_nominal,.65],
                 [b-17,slide_guard_outer,slide_top_nominal,.65],
                 [b-10,slide_guard_outer,slide_top_nominal,.12],
                 [b-5,10.1,slide_top_nominal,-.70],
                 [b-.15,8.65,-.25,-.85]]);
    // Tongue bears beneath the running surface. The two cabinet screws keep
    // the shoulder seated once both halves are installed.
    translate([b-.55,slide_tongue_y,slide_tongue_z]) rotate([90,0,90])
        linear_extrude(16.55) rounded_profile(9.8,6.4,1.35);
}

module front_track_landing() {
    // Bridge the rounded edge of the seat right up to its TPU floor pad.
    // The tongue socket is subtracted from this ledge with the rest of the seat.
    a=front_seat-16; b=front_seat-14;
    hull() for(s=[[a+.10,-.25],[b+.25,-.2]])
        translate([s[0],slide_center_y,(s[1]-7)/2]) rotate([90,0,90])
            linear_extrude(.04) rounded_profile(13.8,7+s[1],.50);
}


function top_hole()=[40,port_from_front+30];
function rear_hole()=[-27,port_from_front-33];

// Lower cable-side branch transfers plug loads into the cabinet and inner rail.

module bracket_upper_boss(x,z) {
    // Flat cabinet bearing face at y=0; 8 mm boss radius leaves 5.7 mm
    // radial material outside the existing 4.6 mm through-bore.
    translate([x,0,z]) rotate([-90,0,0]) cylinder(r=8,h=5.5,$fn=32);
}

// Hull elliptical XZ sections along a 3D centerline. Stations store [x,y,z,rx,ry,rz].
// Each cabinet-root center is offset far enough from its screw axis that the
// existing Ø12 driver relief cannot sever the arm beyond y=5.5.
module bracket_rib(a,b) {
    hull() {
        translate([a[0],a[1],a[2]]) scale([a[3],a[4],a[5]]) sphere(r=1,$fn=24);
        translate([b[0],b[1],b[2]]) scale([b[3],b[4],b[5]]) sphere(r=1,$fn=24);
    }
}

module bracket_path(stations) {
    for(i=[0:len(stations)-2]) bracket_rib(stations[i],stations[i+1]);
}

module cabinet_web() {
    rear=rear_hole(); guide=main_line(.32);
    bracket_upper_boss(rear[0],rear[1]);
    // The upper cabinet land is part of the continuous hinge keeper.

    // Rear curved arm: a 15x12 mm cabinet root offsets beside the screw before
    // y=5.5, then tapers into the socket saddle. It stays behind the port edge as it reaches the cable.
    bracket_path([
        [rear[0],3,rear[1],7.5,2.5,6],
        [rear[0]+10,5.5,rear[1]+10,7.5,3.4,6],
        [-19,5.5+.26*(port_y-5.5),port_z-24,6.5,4.0,5.5],
        [-14,5.5+.56*(port_y-5.5),port_z-15,6,4.0,5.2],
        [-13,port_y-3.3,port_z-11.5,5.5,4,5],
        [-13,port_y,port_z-11.5,5.2,3.8,5.2]
    ]);

    // Short, stiff cross tie from the rear arm to the nearest inner guide,
    // behind the cabinet-facing rail, clear of the loaded laptop.
    bracket_rib([-13,y_inside,port_z-14,5.8,3.8,5.2],
                [guide[0],y_inside,guide[1],5.5,3.8,5.5]);
}

// One swept blade flows from the inside rail, through the cabinet screw land,
// around the rear hinge corner. The same ramp defines the roof and the TPU face.
keeper_end = min(keeper_reach, hinge_solid_run - vent_margin);
keeper_start = 7.0;
// The short bearing and upper screw retain their position. Only the leading
// cheek fans forward, with the largest reach on the room side of the hook.
keeper_shoulder = 17;
keeper_width = keeper_shoulder - keeper_start;
keeper_mid = (keeper_start + keeper_shoulder)/2;
keeper_outer_y = finger_gap + mac_thickness*.85;
keeper_ramp_end = keeper_end-.40;
keeper_ramp_start = max(14.2, keeper_ramp_end-keeper_ramp_run);
guide_run = keeper_ramp_end-keeper_ramp_start;
guide_rise = keeper_ramp_rise*guide_run/keeper_ramp_run;
assert(guide_run >= 6 && vent_margin >= 2,
       "The measured clear corner must accommodate the keeper and its entry ramp.");
assert(keeper_ramp_rise>=1 && keeper_ramp_rise<=9 && keeper_ramp_run>=6,
       "Check the height and run of the receiving ramp.");
function clamp01(u)=max(0,min(1,u));
function eased(u)=let(t=clamp01(u)) t*t*(3-2*t);
function ramp_lift(x)=let(u=clamp01((x-keeper_ramp_start)/guide_run))
    guide_rise*(.42*u*u+.58*u*u*u);
// The tongue broadens smoothly in plan. Its soft nose overhangs the end and
// drawer-facing edge of the PETG, making first contact with an incoming corner.
function cheek_fraction(y)=eased((y-(finger_gap-7.5))/14);
function stiff_end(y)=keeper_shoulder+(keeper_end-1.6-keeper_shoulder)*cheek_fraction(y);
function soft_end(y)=min(keeper_end,stiff_end(y)+1.6);

// Center of each transverse section and its width and depth. The last stage
// runs horizontally across the hinge. Through the fastener the back is trimmed
// flush to the cabinet and the screw counterbore is cut through the same blade.
function blade_path()=let(guide=main_line(.32),root=top_hole(),roof=mac_depth+4.0)
    concat(
      [for(i=[0:15]) let(t=i/15)
        bez([guide[0]+10,y_inside,guide[1]-10,8.0,7.7],
            [guide[0]-1,y_inside,guide[1]+1,11,8.5],
            [root[0]+4,4.0,root[1]-22,21,14.4],
            [root[0],4.3,root[1],23,15.2],t)],
      [for(i=[1:15]) let(t=i/15)
        bez([root[0],4.3,root[1],23,15.2],
            [root[0]-2,4.45,root[1]+11,24,16],
            [keeper_mid+1.6,finger_gap-20,roof-13,19,15.2],
            [keeper_mid+.3,finger_gap-13,roof-5,17.1,13.2],t)],
      [for(i=[1:14]) let(t=i/14)
        bez([keeper_mid+.3,finger_gap-13,roof-5,17.1,13.2],
            [keeper_mid-.1,finger_gap-9,roof-.42,16.0,11.8],
            [keeper_mid,finger_gap-4.9,roof,keeper_width,5.6],
            [keeper_mid,finger_gap-.5,roof,keeper_width,5.4],t)],
      [for(i=[1:8]) let(t=i/8)
        [keeper_mid,(finger_gap-.5)*(1-t)+(keeper_outer_y-.8)*t,
         roof,keeper_width,5.4]],
      [[keeper_mid,keeper_outer_y-.18,roof,keeper_width-.6,4.9],
       [keeper_mid,keeper_outer_y+.12,roof,keeper_width-1.6,4.15]]);
// Points around a filleted section. Sample both flat spans so the longitudinal
// entry curve is present in the mesh, including the inside of the soft pad.
function blade_profile(w,h)=let(r=min(2.35,h/2-.14,w/2-.14))
  [for(k=[0:3]) each concat(
    [for(j=[0:4]) let(a=90*k+90*j/4)
      [(k==0 || k==3 ? 1:-1)*(w/2-r)+r*cos(a),
       (k<2 ? 1:-1)*(h/2-r)+r*sin(a)]],
    (k==0 || k==2) ? [for(j=[1:11])
      [(k==0?1:-1)*(w/2-r)*(1-j/6),(k==0?1:-1)*h/2]] : [])];

function blade_ring(path,i)=let(a=path[i],d=path[min(len(path)-1,i+1)]-path[max(0,i-1)],
    l=norm([d[1],d[2]]),ny=-d[2]/l,nz=d[1]/l,
    fade=clamp01((a[1]-(finger_gap-12))/9)*clamp01((a[2]-mac_depth+5)/5))
    [for(p=blade_profile(a[3],a[4])) let(
        y=a[1]+p[1]*ny,
        // Extend only the drawer-facing side. The curved back stays continuous.
        u=clamp01(.5+p[0]/a[3]),
        x=a[0]+p[0]+fade*u*(stiff_end(a[1])-keeper_shoulder),
        // Taper the top of the free end. Its underside keeps the cam profile.
        thin=fade*eased((x-keeper_ramp_start)/guide_run)*.34)
       [x,y,a[2]+p[1]*nz+fade*ramp_lift(x)-thin*(p[1]+a[4]/2)]];

module keeper_shell() {
    path=blade_path();
    n=len(blade_profile(16,6));m=len(path);
    rings=[for(i=[0:m-1]) each blade_ring(path,i)];
    centers=[for(i=[0,m-1]) let(st=path[i])
        let(x=st[0]+(i==0 ? 0 : (stiff_end(st[1])-keeper_shoulder)/2))
        [x,st[1],st[2]+(i==0 ? 0 : ramp_lift(x))]];
    faces=concat([for(j=[0:n-1]) [m*n,j,(j+1)%n]],
      [for(i=[0:m-2],j=[0:n-1]) each [
        [i*n+j,(i+1)*n+j,(i+1)*n+(j+1)%n],
        [i*n+j,(i+1)*n+(j+1)%n,i*n+(j+1)%n]]],
      [for(j=[0:n-1]) [m*n+1,(m-1)*n+(j+1)%n,(m-1)*n+j]]);
    intersection() {
        polyhedron(points=concat(rings,centers),faces=faces,convexity=14);
        box(-50,100,0,keeper_outer_y+1,60,mac_depth+22);
        // Keep the entire roof inside its declared vent envelope at the Mac.
        union(){box(-50,100,-1,finger_gap-.15,50,mac_depth+22);
                box(-50,keeper_end,-1,keeper_outer_y+1,50,mac_depth+22);}
    }
}

module keeper_pad() {
    z=mac_depth+keeper_play;
    x0=keeper_start+.7;x1=keeper_end;
    y0=finger_gap-1.7;y1=keeper_outer_y+.22;
    xs=[for(i=[0:56]) x0+(x1-x0)*i/56];
    // Long curved triangle in side view, swept forward across the side of
    // the hook. Rounding the XY corners softens an off-center approach.
    outline=concat([[x0,y0]], [for(i=[0:30]) let(y=y0+(y1-y0)*i/30)
          [soft_end(y),y]], [[x0,y1]]);
    intersection() {
        xz_plate(y1,y1-y0) polygon(concat(
            [for(x=xs) [x,z+ramp_lift(x)+max(0,1-(x-x0)/1.1)*.34
                +.42*eased((x-x1+1.25)/1.25)]],
            [for(i=[len(xs)-1:-1:0]) [xs[i],z+2.25+ramp_lift(xs[i])
                -.48*eased((xs[i]-x1+1.3)/1.3)]]));
        translate([0,0,z-.01]) linear_extrude(guide_rise+3)
            offset(r=1.15) offset(delta=-1.15) polygon(outline);
    }
    for(yy=[finger_gap+2.1,finger_gap+8.6])
        translate([keeper_ramp_start-2.4,yy,z+2.1])
            cylinder(h=2,d1=3.0,d2=4.8,$fn=24);
    wing_key=keeper_ramp_start+.57*guide_run;
    translate([wing_key,finger_gap+mac_thickness*.55,z+ramp_lift(wing_key)+2.05])
        cylinder(h=1.8,d1=2.8,d2=4.3,$fn=24);
}


// The shell widens under the return, between the two rails. In side view its
// belly rises towards the cable exit and deepens only where it backs the stop.
module socket_station(x, width, bottom, top, radius) {
    translate([x-.08,port_y,(bottom+top)/2]) rotate([90,0,90])
        linear_extrude(.16) rounded_profile(width,top-bottom,
            min(radius,width/2-.05,(top-bottom)/2-.05));
}

module socket_loft(stations) {
    for(i=[0:len(stations)-2]) hull()
        for(j=[i,i+1]) {
            s=stations[j];
            socket_station(s[0],s[1],s[2],s[3],s[4]);
        }
}

// Rails under the removable cap locate it laterally and carry the tie preload.
module cap_landing_rails() {
    // Tall tapered side keys follow the docking head's envelope. Their lower
    // ends sink into its mass, while the top registers in the cap grooves.
    for (side=[-1,1]) hull() {
        for (x=[socket_rear+1, socket_rear+5, socket_rear+10,
                socket_rear+16, min(socket_rear+19,socket_front-8.7)])
            translate([x,port_y+side*8.8,port_z+socket_floor-2.0])
                cylinder(h=8.25-socket_floor,d=2.2,$fn=16);
        translate([socket_rear+1,port_y+side*8.8,port_z+socket_floor-2.0])
            cylinder(h=8.25-socket_floor,d=2.2,$fn=16);
    }
}

module docking_head() {
    floor_z=port_z+socket_floor;
    stop_bottom=stop_center_z-6.1;
    nose=-stop_liner;
    rear=socket_rear-boot_relief_length-.5;
    span=nose-rear;
    full=bend_r*2+rail_half;
    socket_loft([
        [rear, socket_width-1.6, floor_z-3.0, port_z-1.0, rail_corner],
        [rear+span*.07, socket_width+3.0, floor_z-5.0, port_z+.3, 4.2],
        [rear+span*.23, full*.83, floor_z-5.4, port_z+2.6, 6.0],
        [rear+span*.46, full, min(floor_z-5.0,stop_bottom+5.0), port_z+3.2, 6.9],
        [rear+span*.68, full-.7, min(floor_z-5.0,stop_bottom+.8), port_z+2.6, 6.5],
        [rear+span*.87, socket_width+12, stop_bottom, port_z+1.1, 5.0],
        [nose, socket_width+3.8, stop_bottom+.2, port_z-.4, rail_corner]
    ]);
}

function cap_ties() = [socket_rear+7.5, socket_rear+16.5];

// The tie straps turn around the housing and cap at two points along the
// rigid overmold. Open-ended cross tunnels let the ties cinch from above.
module tie_passage() {
    for (x=cap_ties())
        box(x-tie_width_x/2, x+tie_width_x/2, port_y-28, port_y+28,
            port_z+socket_floor-3.1, port_z+socket_floor-1.5);
}

// Bridge cap snaps over twin landing rails and is trapped by the two cable ties.
// A rear-facing shoulder backs the overmold if the laptop is unplugged by pulling.
cap_outer_half_y = 10.4;
cap_start_x = socket_rear-2.1;
// Stay clear of the Nano YubiKey's swept envelope near the port mouth.
cap_end_x = socket_front-8.5;
cap_foot_z = port_z+4.55;
cap_bridge_bottom_z = port_z+6.9;
cap_top_z = port_z+10.1;
module cap_rigid() {
    difference() {
        union() {
            // Arch spans the connector. Feet descend around its two side shoulders.
            // A small radius on the outside softens edges against fingers and ties.
            minkowski() {
                box(cap_start_x+.8, cap_end_x-.8,
                    port_y-cap_outer_half_y+.8, port_y+cap_outer_half_y-.8,
                    cap_foot_z+.8, cap_top_z-.8);
                sphere(r=.8,$fn=12);
            }
            // Shallow anti-extraction wall sits behind the rigid overmold.
            box(socket_rear-1.45, socket_rear-.25, port_y-5.0, port_y+5.0,
                port_z+4.2, cap_bridge_bottom_z);
        }
        // Clear body top and TPU pad volume, leaving the raised bridge.
        // Stop at the rear wall so its TPU-backed shoulder stays captured.
        box(socket_rear-.25, cap_end_x+.1, port_y-plug_body_y/2-.55,
            port_y+plug_body_y/2+.55, cap_foot_z-.1, cap_bridge_bottom_z);
        // Shallow key pocket anchors the rear TPU stop to the intact wall.
        box(socket_rear-.46, socket_rear-.24, port_y-3.3, port_y+3.3,
            port_z+4.2, cap_bridge_bottom_z+.05);
        // Two flow-through TPU button seats mechanically lock the soft pad.
        for(x=[socket_rear+4.5,socket_rear+12.5]) {
            translate([x,port_y,cap_bridge_bottom_z-.85])
                cylinder(h=cap_top_z-(cap_bridge_bottom_z-.85)+.1,d=2.2,$fn=24);
            translate([x,port_y,cap_top_z-.8])
                cylinder(h=.9,d=3.8,$fn=24);
        }
        // Keyed underside channels accept the landing rails with 0.35 mm side clearance.
        for (side=[-1,1])
                box(cap_start_x-.1, cap_end_x+.1, port_y+side*8.8-1.55,
                port_y+side*8.8+1.55, port_z+socket_floor-2.1, port_z+6.45);
        // Recesses keep each tie centered over the body.
        for (x=cap_ties()) {
            box(x-tie_width_x/2, x+tie_width_x/2, port_y-cap_outer_half_y-.1,
                port_y+cap_outer_half_y+.1, cap_top_z-.9, cap_top_z+.1);
            for (side=[-1,1])
                box(x-tie_width_x/2, x+tie_width_x/2,
                    port_y+side*(cap_outer_half_y-.7), port_y+side*(cap_outer_half_y+.1),
                    cap_foot_z-.1, cap_top_z+.1);
        }
        // Exact TPU subtraction prevents material overlap while the raised
        // buttons and rear contact remain mechanically keyed into the cap.
        cap_soft();
    }
}

module cap_soft() {
    union() {
        // Broad soft contact strip spreads load over the housing.
            box(socket_rear-.15, cap_end_x-1.0,
            port_y-plug_body_y/2-.15, port_y+plug_body_y/2+.15,
            cap_bridge_bottom_z-.85, cap_bridge_bottom_z+.20);
        // Keyed TPU rear stop overlaps its PETG pocket, ending at the plug's
        // rear face. This backs insertion without entering the boot envelope.
        box(socket_rear-.45, socket_rear, port_y-3.15, port_y+3.15,
            port_z+4.35, cap_bridge_bottom_z+.20);
        // Stems and flush heads pass through the necked, counterbored roof.
        for(x=[socket_rear+4.5,socket_rear+12.5]) {
            translate([x,port_y,cap_bridge_bottom_z-.85])
                cylinder(h=cap_top_z-(cap_bridge_bottom_z-.85)-.6,d=2.0,$fn=24);
            translate([x,port_y,cap_top_z-.8])
                cylinder(h=.82,d=3.55,$fn=24);
        }
    }
}

module socket_opening() {
    // The full overmold drops into this throat. The TPU is keyed in the floor.
    // The wider relief above the seat leaves room for the clips to flex.
    difference() {
        box(min(socket_rear-15,-46),socket_front+.9,
            port_y-socket_width/2,port_y+socket_width/2,
            port_z+socket_floor,port_z+42);
        // Follow the rising bottom of the TPU boot clip at the cable exit.
        // The soft part itself cuts the final contact face in the rigid body.
        // This land sits entirely beneath the clip and its flexible jaws.
        heel=socket_rear-boot_relief_length;
        floor_z=port_z+socket_floor;
        xz_plate(port_y+socket_width/2+.1,socket_width+.2)
            polygon([[heel-1,floor_z-.15],[socket_rear+.8,floor_z-.15],
                     [socket_rear+.8,floor_z+.28],[socket_rear-1,floor_z+.32],
                     [heel+1.3,floor_z+1.20],[heel-1,floor_z+2.10]]);
    }
    box(min(socket_rear-15,-46),socket_front+.9,
        port_y-socket_width/2-.65,port_y+socket_width/2+.65,
        port_z+socket_floor+3.6,port_z+42);
    box(-stop_liner,.1,stop_y-7,stop_y+7,stop_center_z-7,
        min(stop_center_z+6,port_z+socket_floor));
}
module nose_stop() {
    // A broad soft face with a narrower stem and a buried retaining shoulder.
    module layer(x,length,w,h,r) {
        translate([x,stop_y,stop_center_z]) rotate([90,0,90])
            linear_extrude(length) rounded_profile(w,h,r);
    }
    layer(-stop_liner,stop_liner,10.8,9.2,2);
    layer(-4.0,4.0-stop_liner+eps,6,5.3,1.3);
    layer(-6.3,2.3+eps,8.8,7.2,1.65);
}
// Positive-fit socket at seat 3. The mouth has a short flared lead-in and a
// closed end; screw access remains below the laptop and outside its envelope.
module key_channel_slice(x,length,width,height) {
    translate([x,slide_tongue_y,slide_tongue_z]) rotate([90,0,90])
        linear_extrude(length) rounded_profile(width,height,min(1.7,width/2-.1,height/2-.1));
}
module slide_socket_cut() {
    hull() {
        key_channel_slice(253.8,.25,12.0,8.0);
        key_channel_slice(257.0,.25,10.6,7.0);
    }
    key_channel_slice(256.8,15.2,10.6,7.0);
}
module rigid_main_with_keeper() {
    difference() {
        union(){ribbon();shelf(front_seat,front_screw);cabinet_web();docking_head();cap_landing_rails();keeper_shell();front_track_landing();}
        socket_opening();
        tie_passage();
        hole_y(front_screw,-1,24,4.6,14);
        for(q=[rear_hole(),top_hole()]) hole_y(q[0],-1,q[1],4.6,13);
        hole_y(front_screw,5.5,24,12,16);
        for(q=[rear_hole(),top_hole()]) hole_y(q[0],5.5,q[1],12,65);
        slide_socket_cut();
        if(usb_port=="hingeward")
            box(-9,1,port_y-5,port_y+5,port_z-port_spacing-5.8,port_z-port_spacing+5.8);
        soft_main_with_keeper();
    }
}

module rigid_base() {
    difference() {
        union(){shelf(rear_seat,rear_seat);slide_rail();}
        hole_y(rear_seat,-1,24,4.6,14);
        hole_y(rear_seat,5.5,24,12,16);
        soft_base();
    }
}

module rounded_profile(width, height, r) {
    hull() for (u = [-width / 2 + r, width / 2 - r],
                v = [-height / 2 + r, height / 2 - r])
        translate([u, v]) circle(r = r);
}

module plug_axis(x, length) {
    // Local XY becomes YZ, so a 2D cross section extrudes along the plug axis.
    translate([x, port_y, port_z]) rotate([90, 0, 90]) linear_extrude(length) children();
}

// Socket axes are axial length, case thickness and distance up the laptop.
assert(plug_body_y >= 5 && plug_body_y <= 13 && plug_body_z >= 8 && plug_body_z <= 15);
assert(shoulder_gap >= 0 && shoulder_gap <= 4 && cable_stem < plug_body_y);
assert(boot_length >= 5 && boot_length <= 18 && cord_diameter <= cable_stem);
assert(boot_squeeze >= 0 && boot_squeeze <= .65 && cable_stem > 2.8);
boot_relief_length = min(boot_length-.7,15.3);

assert(plug_body_length >= 13 && plug_body_length <= 36);

module axial_section(x,length) {
    translate([x,port_y,port_z]) rotate([90,0,90]) linear_extrude(length) children();
}

// A low TPU saddle blends into the rail shoulders. A split cuff grips the
// strain relief behind the overmold. The plug nose is exposed up to the Mac.
module cable_liner_blank() {
    b=port_z+socket_floor;
    w=socket_width;
    crest=port_z+cable_stem/2+1.35;
    mid=port_z+1.0;
    nose=socket_front-1.0;
    socket_loft([
        [socket_rear-boot_relief_length+.08,cable_stem+3.0,b+1.3,crest-.45,rail_corner],
        [socket_rear-boot_relief_length+1.3,cable_stem+4.0,b+.65,crest,rail_corner],
        [socket_rear-1.0,cable_stem+4.2,b,crest,rail_corner],
        [socket_rear+.75,w-.35,b,crest-.45,rail_corner],
        [socket_rear+plug_body_length*.19,w,b,mid+.35,rail_corner],
        [socket_rear+plug_body_length*.39,w,b,mid,rail_corner],
        [socket_rear+plug_body_length*.66,w,b,mid,rail_corner],
        [nose-2.6,w-.55,b,mid-.3,rail_corner],
        [nose-.08,w-2.0,b+.5,mid-1.45,rail_corner]
    ]);
}

module open_bore(width,height,slit,corner) {
    rounded_profile(width,height,corner);
    translate([-slit/2,0]) square([slit,height+5]);
}

module socket_tpu() {
    difference() {
        cable_liner_blank();
        axial_section(socket_rear,plug_body_length+1)
            open_bore(plug_body_y-.2,plug_body_z-.1,plug_body_y-.2,1.4);
        // Ribbed rubber boot uses a rectangular relieved pocket that tapers to
        // the smaller braided cable. The opening stays upward for top loading.
        hull() {
            axial_section(socket_rear-boot_relief_length-.04,.08)
                open_bore(cable_stem+1.2,cable_stem+1.6,cable_stem+.9,1.5);
            axial_section(socket_rear+.75,.08)
                open_bore(boot_width_y+1.3,boot_height_z+.9,boot_width_y+1.1,1.7);
        }
    }
    for(x=concat([socket_rear+3],plug_body_length>=21 ? [socket_front-11] : []))
        translate([x,port_y,port_z+socket_floor-2.4])
            cylinder(d1=5.5,d2=3.1,h=2.4+eps);
}

module soft_main_with_keeper() {
    socket_tpu();
    keeper_pad();
    for(t=[.37,.68],s=[-1,1]) {
        st=straight(t,s);
        face=s<0 ? upper_y_in : upper_y_out;
        // Narrow pads track the slope of each rail, on its inward face.
        translate([st[0],face,st[2]]) rotate([0,atan2(-(main_line(t+.001)[1]-main_line(t-.001)[1]),main_line(t+.001)[0]-main_line(t-.001)[0]),0])
            side_pad(0,0,-2.8,-s,5.6);
    }
    for (x = [front_seat]) {
        side_pad(x, inner-0.2, 1.5, 1,5);
        side_pad(x, outer+0.2, 1.5, -1,5);
    }
    for (x = [front_seat]) {
        box(x - 14, x + 14, finger_gap - 0.5, finger_gap + mac_thickness + 0.5,
            shoe_floor, shoe_floor + seat_pad_thickness);
        for (u = [x - 10, x + 10])
            translate([u, stop_y, shoe_floor - 2.8])
                cylinder(h = 2.8 + eps, d1 = 7, d2 = 4);
    }
    nose_stop();
}

module soft_base() {
    x=rear_seat;
    side_pad(x, inner-0.2, 1.5, 1,5);
    side_pad(x, outer+0.2, 1.5, -1,5);
    box(x - 14, x + 14, finger_gap - 0.5, finger_gap + mac_thickness + 0.5,
        shoe_floor, shoe_floor + seat_pad_thickness);
    for (u = [x - 10, x + 10])
        translate([u, stop_y, shoe_floor - 2.8])
            cylinder(h = 2.8 + eps, d1 = 7, d2 = 4);
}

// Keys and a soft face share a single cross-section along each guide.
module side_pad(x,y,z,sign,height=10) {
    proud = side_liner - 0.2;
    translate([x,y,z]) scale([1,sign,1]) linear_extrude(height)
        polygon([[-6,proud],[6,proud],[6,-0.2],[2,-0.2],
                 [3.2,-2.8],[-3.2,-2.8],[-2,-0.2],[-6,-0.2]]);
}

module liners() {
    color("#000000") {
        for (x = [rear_seat,front_seat])
            box(x - 14, x + 14, finger_gap - 0.5, finger_gap + mac_thickness + 0.5, -0.2, 0);
        for(t=[.37,.68],s=[-1,1]) {
            st=straight(t,s); face=s<0 ? upper_y_in : upper_y_out;
            translate([st[0],face,st[2]]) rotate([0,atan2(-(main_line(t+.001)[1]-main_line(t-.001)[1]),main_line(t+.001)[0]-main_line(t-.001)[0]),0])
                scale([1,-s,1]) box(-6,6,side_liner-0.2,side_liner,-2.8,2.8);
        }
        for(x=[rear_seat,front_seat],s=[-1,1]) {
            face=s<0 ? inner-.2 : outer+.2;
            translate([x,face,0]) scale([1,-s,1]) box(-6,6,side_liner-0.2,side_liner,1.5,6.5);
        }
    }
}

module laptop_reference() {
    translate([slide_out, 0, 0]) color("#ADB8C6") difference() {
        xz_plate(finger_gap + mac_thickness, mac_thickness)
            translate([mac_width / 2, mac_depth / 2])
                rounded_profile(mac_width, mac_depth, 7);
        for (z = [port_from_front, port_from_front + port_spacing])
            translate([0, 0, z - port_z])
                plug_axis(-eps, 7.5) rounded_profile(3.2, 8.8, 1.5);
    }
}

module nano_reference() {
    z = port_from_front + (usb_port == "frontward" ? port_spacing : 0);
    translate([slide_out - 5.5, port_y, z]) rotate([90, 0, 90]) color("#303136")
        linear_extrude(5.5) rounded_profile(7, 10.1, 2);
}

module cable_jacket_reference() {
    plug_axis(socket_rear,plug_body_length)
        rounded_profile(plug_body_y,plug_body_z,min(2.4,plug_body_y/2-.1));
    // Dark rectangular rubber boot with its visible molded grip ribs.
    plug_axis(socket_rear-boot_length,boot_length+eps)
        rounded_profile(5.8,6.3,1.5);
    for(i=[0:3]) {
        x=socket_rear-boot_length+i*3.65+.65;
        w=5.8+i*.36;
        h=6.3+i*.42;
        hull() {
            axial_section(x,.22) rounded_profile(w+.42,h+.42,1.65);
            axial_section(x+.62,.22) rounded_profile(w+.42,h+.42,1.65);
        }
    }
    plug_axis(socket_rear-boot_length-62,62+eps) circle(d=cord_diameter);
}
module cable_tip_reference() {
    plug_axis(socket_front,plug_metal_length) rounded_profile(2.5,8.3,1.15);
}
module cable_reference() {
    color("#242629") cable_jacket_reference();
    color("#B9BEC2") cable_tip_reference();
}

module handed() {
    if (dock_end == "left") mirror([1, 0, 0]) children();
    else children();
}

// The upper cabinet screw secures the top retainer. The joint follows
// the selected port height and stays on the straight section of the root.
function keeper_seam_z() = usb_port == "hingeward" ? port_from_front-6 : port_from_front-12;
function keeper_joint_x() = 39.6;
function keeper_joint_y() = 13.6;
function keeper_key_run() = 6;
keeper_key_clearance = .22; // offset on every vertical wall

module keeper_upper_region() {
    // A validated side-plane mask follows the mast and avoids the nearby guide.
    z = keeper_seam_z();
    union() {
        xz_plate(24,25)
            polygon([[30.95,z],[65,z],[65,top_hole()[1]],
                     [19,top_hole()[1]],[19,z+24],[26,z+10]]);
        box(-8,65,-1,65,top_hole()[1]-5,mac_depth+30);
    }
}

module keeper_key_section(clearance=0) {
    // The two bevelled upper corners form a printable roof inside the socket.
    // A clipped lower corner keys the orientation.
    offset(delta=clearance) scale([1,.8])
        polygon([[-3.9,-2.5],[4.1,-2.5],[4.1,.15],[2.5,2.5],[-2.2,2.5],[-4.1,.15],[-4.1,-1.7]]);
}

module keeper_key_slice(z,clearance=0) {
    translate([keeper_joint_x(),keeper_joint_y(),z])
        linear_extrude(.04) keeper_key_section(clearance);
}

module keeper_tenon() {
    z=keeper_seam_z();
    run=keeper_key_run();
    union() {
        hull() {
            keeper_key_slice(z-run,-.65);
            keeper_key_slice(z-run+1.15);
        }
        translate([keeper_joint_x(),keeper_joint_y(),z-run+1.14])
            linear_extrude(run-1.14+.25) keeper_key_section();
    }
}

module keeper_socket() {
    z=keeper_seam_z();
    run=keeper_key_run();
    translate([keeper_joint_x(),keeper_joint_y(),z-run-.40])
        linear_extrude(run+.41)
            keeper_key_section(keeper_key_clearance);
    hull() {
        keeper_key_slice(z-.70,keeper_key_clearance);
        keeper_key_slice(z+.01,keeper_key_clearance+.40);
    }
}

module rail_frame_without_keeper() {
    difference() {
        children();
        keeper_upper_region();
        keeper_socket();
    }
}

module keeper_rigid_piece() {
    union() {
        intersection() { children(); keeper_upper_region(); }
        keeper_tenon();
    }
}

module main_soft_without_keeper() {
    difference() { children(); keeper_upper_region(); }
}

// The two alignment joints are captured by the cabinet fixings after assembly.
module modular_petg(module_name) {
    if(module_name=="main") rail_frame_without_keeper() rigid_main_with_keeper();
    if(module_name=="cap") cap_rigid();
    if(module_name=="base") rigid_base();
    if(module_name=="keeper") keeper_rigid_piece() rigid_main_with_keeper();
}

module modular_tpu(module_name) {
    if(module_name=="main") main_soft_without_keeper() soft_main_with_keeper();
    if(module_name=="cap") cap_soft();
    if(module_name=="base") soft_base();
    if(module_name=="keeper") intersection() { keeper_pad(); keeper_upper_region(); }
}


module fitted_wear_tape() {
    a=rear_seat+14; b=front_seat-16;
    stations=[[rear_seat-14,-.2],[a,-.2],[a+.15,-.25],[a+4,slide_top_nominal],
              [b-5,slide_top_nominal],[b-.15,-.25],[b+.10,-.25],
              [front_seat-14,-.2],[front_seat+14,-.2]];
    color("#384642") {
        for(i=[0:len(stations)-2]) hull()
            for(j=[i,i+1]) translate([stations[j][0],stop_y-6,stations[j][1]])
                cube([.01,12,.20]);
        difference() {
            liners();
            box(rear_seat-15,front_seat+15,finger_gap-1,finger_gap+mac_thickness+1,-.21,.01);
        }
    }
}

module modular_assembly(exploded=false, computer=false) {
    for(m=["main","base","keeper","cap"]) {
        offset_vector = !exploded ? [0,0,0] :
            m=="base" ? [-48,0,0] : m=="keeper" ? [0,0,40] : m=="cap" ? [0,0,28] : [0,0,0];
        translate(offset_vector) {
            color("#FFFFFF") modular_petg(m);
            color("#000000") modular_tpu(m);
        }
    }
    if(!exploded) fitted_wear_tape();
    if(computer) {
        laptop_reference(); nano_reference(); cable_reference();
        if(show_cabinet) color("#C8B398",.55)
            box(-117,mac_width+92,-15,-.07,-44,mac_depth+42);
    }
}

if(part=="assembled" || part=="exploded" || part=="installed")
    handed() modular_assembly(part=="exploded",part=="installed");

for(m=["main","base","keeper","cap"]) {
    if(part==str(m,"_petg")) handed() modular_petg(m);
    if(part==str(m,"_tpu")) handed() modular_tpu(m);
}

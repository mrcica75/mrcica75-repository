shader_type canvas_item;
uniform vec2 player_pos = vec2(480.0,340.0);
uniform vec2 facing = vec2(0.0,1.0);
uniform float charge = 0.0;
void fragment(){
 vec2 offset = UV*vec2(960.0,640.0)-player_pos;
 float d = length(offset);
 float angle = dot(offset/max(d,0.001),normalize(facing));
 float cone = smoothstep(0.65,0.88,angle);
 float reach = mix(65.0,410.0,charge);
 float beam = cone*(1.0-smoothstep(reach*0.25,reach,d));
 float halo = (1.0-smoothstep(12.0,mix(28.0,95.0,charge),d))*0.65;
 float light = max(beam,halo)*sqrt(charge);
 COLOR = vec4(0.015,0.012,0.025,1.0-light);
}

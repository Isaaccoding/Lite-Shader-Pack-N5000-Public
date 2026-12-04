#version 120
#include "/lib/settings.glsl"
#include "/lib/light_fragment.glsl"

uniform sampler2D texture;
uniform vec4 entityColor;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;

/* DRAWBUFFERS:0 */
void main() {
    vec4 tex = texture2D(texture, texcoord) * glcolor;
    if (tex.a < 0.1) discard;
    tex.rgb = mix(tex.rgb, entityColor.rgb, entityColor.a); // damage flash, creeper fuse
    vec3 light = computeLight(fixLightmap(lmcoord), 1.0);
    gl_FragData[0] = vec4(vibrance(tex.rgb, ALBEDO_VIBRANCE) * light, tex.a);
}

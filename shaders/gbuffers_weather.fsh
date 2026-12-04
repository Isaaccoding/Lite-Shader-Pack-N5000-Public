#version 120
#include "/lib/settings.glsl"
#include "/lib/light_fragment.glsl"

uniform sampler2D texture;

varying vec2 texcoord;
varying vec4 glcolor;

/* DRAWBUFFERS:0 */
void main() {
    vec4 tex = texture2D(texture, texcoord) * glcolor;
    if (tex.a < 0.02) discard;
    vec3 light = computeLight(vec2(0.0, 1.0), 0.0);
    gl_FragData[0] = vec4(tex.rgb * light * 1.2, tex.a * 0.8);
}

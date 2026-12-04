#version 120
// Sun and moon
uniform sampler2D texture;

varying vec2 texcoord;
varying vec4 glcolor;

/* DRAWBUFFERS:0 */
void main() {
    vec4 tex = texture2D(texture, texcoord) * glcolor;
    gl_FragData[0] = vec4(tex.rgb * 1.25, tex.a);
}

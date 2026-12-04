#version 120
// Vanilla already tints clouds by time of day and weather through the vertex colour
uniform sampler2D texture;

varying vec2 texcoord;
varying vec4 glcolor;

/* DRAWBUFFERS:0 */
void main() {
    vec4 tex = texture2D(texture, texcoord) * glcolor;
    gl_FragData[0] = vec4(tex.rgb * 1.08, tex.a);
}

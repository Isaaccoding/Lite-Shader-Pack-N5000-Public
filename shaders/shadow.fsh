#version 120
uniform sampler2D texture;

varying vec2 texcoord;

void main() {
    vec4 c = texture2D(texture, texcoord);
    if (c.a < 0.3) discard; // cut-out blocks (leaves, plants) only, no coloured shadows
    gl_FragData[0] = vec4(c.rgb, 1.0);
}

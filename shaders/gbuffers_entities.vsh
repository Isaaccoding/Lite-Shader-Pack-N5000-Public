#version 120
// Mobs, item frames, dropped items: lit like terrain, with the hurt flash
#include "/lib/settings.glsl"
#include "/lib/light_vertex.glsl"

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    gl_Position = ftransform();
    lightSetup(normalize(gl_NormalMatrix * gl_Normal));
}

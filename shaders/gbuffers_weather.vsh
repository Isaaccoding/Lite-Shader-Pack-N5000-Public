#version 120
#include "/lib/settings.glsl"
#include "/lib/light_vertex.glsl"

varying vec2 texcoord;
varying vec4 glcolor;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    glcolor = gl_Color;
    gl_Position = ftransform();
    lightSetup(normalize(upPosition)); // ambient sky light, so rain is dark at night
}

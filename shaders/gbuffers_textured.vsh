#version 120
// Particles and fallback for anything without its own program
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

    vec3 n = gl_Normal;
    if (dot(n, n) < 0.01) n = vec3(0.0, 1.0, 0.0); // particles can have no normal
    lightSetup(normalize(gl_NormalMatrix * n));
}

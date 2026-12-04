#version 120
// Shadow pass. With SHADOWS off everything is pushed outside the clip volume.
#include "/lib/settings.glsl"
#include "/lib/shadow_common.glsl"

attribute vec4 mc_Entity;

varying vec2 texcoord;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
#ifdef SHADOWS
    gl_Position = ftransform();
    gl_Position.xyz = distortShadow(gl_Position.xyz);
    if (mc_Entity.x > 10002.5 && mc_Entity.x < 10003.5) gl_Position = vec4(10.0); // water casts no shadow
#else
    gl_Position = vec4(10.0);
#endif
}

#version 120
// Terrain: vanilla lightmap + cheap sun/moon term, optional shadows, waving foliage
#include "/lib/settings.glsl"
#include "/lib/light_vertex.glsl"

attribute vec4 mc_Entity;
attribute vec2 mc_midTexCoord;

uniform vec3 cameraPosition;
uniform float frameTimeCounter;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying vec3 relPos;
varying float isEmissive;
varying float isLeafV;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;

    vec3 nView = gl_NormalMatrix * gl_Normal;
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    vec3 wp = (gbufferModelViewInverse * viewPos).xyz; // camera-relative world position

    float id = mc_Entity.x;
    float isLeaf = float(id > 10000.5 && id < 10001.5);
    float isPlantId = float(id > 10001.5 && id < 10002.5);
    isEmissive = float(id > 10003.5 && id < 10004.5);
    isLeafV = isLeaf;
    if (isPlantId > 0.5) nView = gl_NormalMatrix * vec3(0.0, 1.0, 0.0); // even lighting on plants

#ifdef WAVING_FOLIAGE
    float isPlant = isPlantId * float(gl_MultiTexCoord0.t < mc_midTexCoord.t); // only the top half moves
    float amp = isLeaf * 0.035 + isPlant * 0.08;
    if (amp > 0.0) {
        vec3 w = wp + cameraPosition;
        float s = sin(frameTimeCounter * 1.7 + w.x * 0.9 + w.z * 0.7);
        float c = cos(frameTimeCounter * 1.3 + w.x * 0.6 - w.z * 0.8);
        wp.xz += vec2(s, c) * amp * WAVE_STRENGTH;
        viewPos = gbufferModelView * vec4(wp, 1.0);
    }
#endif

    relPos = wp;
    gl_Position = gl_ProjectionMatrix * viewPos;
    lightSetup(normalize(nView));
}

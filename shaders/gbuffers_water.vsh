#version 120
// Water and other translucent blocks (glass, ice).
#include "/lib/settings.glsl"
#include "/lib/light_vertex.glsl"

attribute vec4 mc_Entity;

uniform vec3 cameraPosition;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying vec3 viewPosV;
varying vec3 nViewV;
varying vec3 worldPosV;
varying float isWater;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    isWater = float(mc_Entity.x > 10002.5 && mc_Entity.x < 10003.5);

    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    viewPosV = viewPos.xyz;
    worldPosV = (gbufferModelViewInverse * viewPos).xyz + cameraPosition;
    nViewV = normalize(gl_NormalMatrix * gl_Normal);
    gl_Position = gl_ProjectionMatrix * viewPos;
    lightSetup(nViewV);
}

#version 120
// Main post pass: cheap depth AO (4 taps) + fog. 1 colour read + 5 depth reads per pixel.
// (The torch "glow" is applied while shading the terrain, so no extra buffer is needed.)
#include "/lib/settings.glsl"

uniform sampler2D colortex0;
uniform sampler2D depthtex0;
uniform float near;
uniform float far;
uniform float viewWidth;
uniform float viewHeight;
uniform float rainStrength;
uniform int isEyeInWater;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 fogColor;
uniform mat4 gbufferProjectionInverse;

varying vec2 texcoord;

float linZ(float d) {
    return near * far / (far - d * (far - near));
}

/* DRAWBUFFERS:0 */
void main() {
    vec3 color = texture2D(colortex0, texcoord).rgb;
    float depth = texture2D(depthtex0, texcoord).r;

    if (depth < 1.0) {
        float zc = linZ(depth);

#ifdef AO
        if (zc > 1.5) { // skip the hand and things right in front of the camera
            vec2 px = 1.0 / vec2(viewWidth, viewHeight);
            float rad = clamp(40.0 / zc, 1.5, 6.0);
            vec2 o1 = vec2(rad, rad) * px;
            vec2 o2 = vec2(rad, -rad) * px;
            float a1 = linZ(texture2D(depthtex0, texcoord + o1).r);
            float b1 = linZ(texture2D(depthtex0, texcoord - o1).r);
            float a2 = linZ(texture2D(depthtex0, texcoord + o2).r);
            float b2 = linZ(texture2D(depthtex0, texcoord - o2).r);
            // Opposite taps are averaged: a flat floor seen at a low angle gives 0, only real creases give > 0.
            float d1 = zc - 0.5 * (a1 + b1);
            float d2 = zc - 0.5 * (a2 + b2);
            float L = rad * zc * 0.003; // world size of the sample offset
            float occ = clamp(d1 / L, 0.0, 1.0) * (1.0 - smoothstep(0.4, 1.2, d1))
                      + clamp(d2 / L, 0.0, 1.0) * (1.0 - smoothstep(0.4, 1.2, d2));
            color *= 1.0 - AO_STRENGTH * 0.55 * occ;
        }
#endif

        // fog, blended towards the sky's horizon colour
        vec4 vp = gbufferProjectionInverse * vec4(texcoord * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
        float dist = length(vp.xyz / vp.w);
        vec3 fc = vibrance(fogColor, SKY_VIBRANCE * 0.9); // matches the sky shader's horizon
        float f;
        if (isEyeInWater == 1) {
            f = 1.0 - exp(-dist * 0.07);
        } else if (isEyeInWater == 2) {
            f = 1.0 - exp(-dist * 0.6);
        } else {
            float dens = FOG_DENSITY * (1.0 + rainStrength * 1.5);
            float x = max(dist * 0.0045 * dens, 0.0001);
            f = 1.0 - exp(-pow(x, 1.6));
            float sk = float(eyeBrightnessSmooth.y) / 240.0;
            fc *= mix(0.2, 1.0, sk); // dark fog in caves
        }
        color = mix(color, fc, clamp(f, 0.0, 1.0));
    }

    gl_FragData[0] = vec4(color, 1.0);
}

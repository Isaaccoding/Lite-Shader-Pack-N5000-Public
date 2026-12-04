#version 120
// FXAA-lite (FXAA 3.11 style, 5 reads on flat areas, 9 on edges)
#include "/lib/settings.glsl"

uniform sampler2D colortex0;
uniform float viewWidth;
uniform float viewHeight;

varying vec2 texcoord;

float luma(vec3 c) {
    return dot(c, vec3(0.299, 0.587, 0.114));
}

/* DRAWBUFFERS:0 */
void main() {
    vec3 rgbM = texture2D(colortex0, texcoord).rgb;

#ifdef FXAA
    vec2 px = 1.0 / vec2(viewWidth, viewHeight);
    vec3 rgbNW = texture2D(colortex0, texcoord + vec2(-1.0, -1.0) * px).rgb;
    vec3 rgbNE = texture2D(colortex0, texcoord + vec2(1.0, -1.0) * px).rgb;
    vec3 rgbSW = texture2D(colortex0, texcoord + vec2(-1.0, 1.0) * px).rgb;
    vec3 rgbSE = texture2D(colortex0, texcoord + vec2(1.0, 1.0) * px).rgb;

    float lM = luma(rgbM);
    float lNW = luma(rgbNW);
    float lNE = luma(rgbNE);
    float lSW = luma(rgbSW);
    float lSE = luma(rgbSE);
    float lMin = min(lM, min(min(lNW, lNE), min(lSW, lSE)));
    float lMax = max(lM, max(max(lNW, lNE), max(lSW, lSE)));

    if (lMax - lMin < max(0.03, lMax * 0.125)) { // not an edge
        gl_FragData[0] = vec4(rgbM, 1.0);
        return;
    }

    vec2 dir;
    dir.x = -((lNW + lNE) - (lSW + lSE));
    dir.y = ((lNW + lSW) - (lNE + lSE));
    float dirReduce = max((lNW + lNE + lSW + lSE) * 0.03125, 1.0 / 128.0);
    float rcpDirMin = 1.0 / (min(abs(dir.x), abs(dir.y)) + dirReduce);
    dir = clamp(dir * rcpDirMin, vec2(-4.0), vec2(4.0)) * px;

    vec3 rgbA = 0.5 * (texture2D(colortex0, texcoord + dir * (1.0 / 3.0 - 0.5)).rgb
                     + texture2D(colortex0, texcoord + dir * (2.0 / 3.0 - 0.5)).rgb);
    vec3 rgbB = rgbA * 0.5 + 0.25 * (texture2D(colortex0, texcoord + dir * -0.5).rgb
                                   + texture2D(colortex0, texcoord + dir * 0.5).rgb);
    float lB = luma(rgbB);
    vec3 outc = (lB < lMin || lB > lMax) ? rgbA : rgbB;
    gl_FragData[0] = vec4(outc, 1.0);
#else
    gl_FragData[0] = vec4(rgbM, 1.0);
#endif
}

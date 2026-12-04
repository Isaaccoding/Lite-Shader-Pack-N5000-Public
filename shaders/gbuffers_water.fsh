#version 120
// Water: procedural ripples (math only, no extra texture reads), sky reflection, sun/moon glint, fresnel.
#include "/lib/settings.glsl"
#include "/lib/light_fragment.glsl"

uniform sampler2D texture;
uniform vec3 skyColor;
uniform vec3 fogColor;
uniform vec3 sunPosition;
uniform vec3 upPosition;
uniform mat4 gbufferModelViewInverse;
uniform float frameTimeCounter;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying vec3 viewPosV;
varying vec3 nViewV;
varying vec3 worldPosV;
varying float isWater;

/* DRAWBUFFERS:0 */
void main() {
    vec4 tex = texture2D(texture, texcoord);
    vec2 lm = fixLightmap(lmcoord);
    vec3 light = computeLight(lm, 1.0);

    if (isWater > 0.5) {
        vec3 nW = normalize(mat3(gbufferModelViewInverse) * normalize(nViewV));
        vec3 vW = normalize(mat3(gbufferModelViewInverse) * viewPosV); // camera -> surface

#ifdef WATER_WAVES
        // sum of three travelling waves, slope computed analytically
        float t = frameTimeCounter;
        vec2 p = worldPosV.xz;
        float a1 = dot(p, vec2(0.9, 0.4)) * 1.7 + t * 1.3;
        float a2 = dot(p, vec2(-0.5, 1.0)) * 2.9 + t * 1.9;
        float a3 = dot(p, vec2(0.3, -1.0)) * 5.3 - t * 2.6;
        vec2 slope = vec2(0.9, 0.4) * (cos(a1) * 0.030)
                   + vec2(-0.5, 1.0) * (cos(a2) * 0.020)
                   + vec2(0.3, -1.0) * (cos(a3) * 0.010);
        nW = normalize(nW + vec3(slope.x, 0.0, slope.y) * (abs(nW.y) * 3.0));
#endif

        vec3 R = reflect(vW, nW);
        float fr = 0.04 + 0.96 * pow(1.0 - clamp(dot(-vW, nW), 0.0, 1.0), 5.0);

        // reflected sky, same colours as the sky shader
        vec3 sky = mix(fogColor, skyColor, smoothstep(0.0, 0.5, R.y));
        sky = vibrance(sky, SKY_VIBRANCE) * (0.45 + 0.55 * lm.y);

        // sun (or moon) glint
        vec3 sW = normalize(mat3(gbufferModelViewInverse) * normalize(sunPosition));
        vec3 L = dot(sW, normalize(mat3(gbufferModelViewInverse) * upPosition)) >= 0.0 ? sW : -sW;
        float g = pow(max(dot(R, L), 0.0), 220.0) + 0.12 * pow(max(dot(R, L), 0.0), 12.0);
        vec3 glint = sunCol * g * 2.2 * lm.y;

        float lum = dot(tex.rgb, vec3(0.3333));
        vec3 wcol = vibrance(glcolor.rgb, 1.2) * (0.45 + lum * 0.9) * light;
        vec3 c = mix(wcol, sky, clamp(fr * 0.85, 0.0, 1.0)) + glint;
        float a = clamp(mix(WATER_OPACITY, 1.0, fr * 0.7) + g * 0.5, 0.0, 1.0);
        gl_FragData[0] = vec4(c, a);
    } else {
        vec4 t = tex * glcolor;
        if (t.a < 0.02) discard;
        gl_FragData[0] = vec4(vibrance(t.rgb, ALBEDO_VIBRANCE) * light, t.a);
    }
}

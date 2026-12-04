#version 120
// Procedural sky: saturated gradient, soft sun/moon halo, horizon haze. No texture reads. Vanilla stars.
#include "/lib/settings.glsl"

uniform float viewWidth;
uniform float viewHeight;
uniform mat4 gbufferProjectionInverse;
uniform vec3 sunPosition;
uniform vec3 upPosition;
uniform vec3 skyColor;
uniform vec3 fogColor;
uniform float rainStrength;

varying vec4 glcolor;

/* DRAWBUFFERS:0 */
void main() {
    // stars are drawn white (r == g == b) with their brightness in alpha
    float isStar = float(glcolor.r == glcolor.g && glcolor.g == glcolor.b && glcolor.r > 0.0);
    if (isStar > 0.5) {
        gl_FragData[0] = vec4(glcolor.rgb, glcolor.a);
        return;
    }

    vec4 p = gbufferProjectionInverse * vec4(gl_FragCoord.xy / vec2(viewWidth, viewHeight) * 2.0 - 1.0, 1.0, 1.0);
    vec3 dir = normalize(p.xyz / p.w);
    float h = dot(dir, normalize(upPosition));

    vec3 zen = vibrance(skyColor, SKY_VIBRANCE);
    vec3 hor = vibrance(fogColor, SKY_VIBRANCE * 0.9);
    vec3 sky = mix(hor, zen, pow(smoothstep(0.0, 0.7, h), 0.8));

    vec3 sv = normalize(sunPosition);
    float sunUp = dot(sv, normalize(upPosition));
    float sg = max(dot(dir, sv), 0.0);
    float day = smoothstep(-0.1, 0.2, sunUp);
    // wide halo and a tighter core around the sun, tinted warm near the horizon
    vec3 sunTint = mix(vec3(1.0, 0.45, 0.2), vec3(1.0, 0.85, 0.6), smoothstep(0.0, 0.5, sunUp));
    sky += sunTint * (pow(sg, 6.0) * 0.28 + pow(sg, 40.0) * 0.35) * day * (1.0 - rainStrength * 0.8);
    // moon halo
    float mg = max(dot(dir, -sv), 0.0);
    sky += vec3(0.10, 0.14, 0.26) * pow(mg, 10.0) * (1.0 - day) * 0.6;

    gl_FragData[0] = vec4(sky, 1.0);
}

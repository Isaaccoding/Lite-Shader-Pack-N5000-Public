// Fragment side of the lighting model. Needs settings.glsl included first.
varying vec3 ambCol;
varying vec3 sunCol;
varying float sunDiff;
varying float ambShade;

// vanilla lightmap coordinates run from about 1/32 to 31/32
vec2 fixLightmap(vec2 lm) {
    return clamp((lm - 0.0313) * 1.0667, 0.0, 1.0);
}

// shadowK: 1.0 = fully lit by the sun, 0.0 = in shadow
vec3 computeLight(vec2 lm, float shadowK) {
    float skyL = lm.y * lm.y;

    vec3 amb = ambCol * skyL * ambShade;
    vec3 sun = sunCol * (sunDiff * shadowK * smoothstep(0.55, 0.95, lm.y));

    vec3 tCol = mix(vec3(1.0, 0.84, 0.66), vec3(1.0, 0.50, 0.17), TORCH_WARMTH);
    float tl = pow(lm.x, 3.2) * TORCH_INTENSITY * 1.5;
    tl *= 1.0 - 0.5 * skyL * clamp(ambCol.g * 2.0, 0.0, 1.0);
    vec3 torch = tCol * tl;

    vec3 l = amb + sun + torch + vec3(0.010);
    l = 1.0 - exp(-l * 1.4);          // soft clip, keeps colours from blowing out
    return pow(l, vec3(0.4545));      // linear light -> gamma space (albedo stays in gamma space)
}

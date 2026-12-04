// Per-vertex lighting setup. Everything that does not change across a face
// is computed here so the fragment shader stays tiny.
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform vec3 sunPosition;
uniform vec3 upPosition;
uniform float rainStrength;

varying vec3 ambCol;
varying vec3 sunCol;
varying float sunDiff;
varying float ambShade;

// nView: normal in view space
void lightSetup(vec3 nView) {
    vec3 sunV = normalize(sunPosition);
    float sunUp = dot(sunV, normalize(upPosition));
    float day = smoothstep(-0.12, 0.22, sunUp);
    float dusk = 1.0 - smoothstep(0.0, 0.4, abs(sunUp));

    vec3 nW = normalize(mat3(gbufferModelViewInverse) * nView);
    vec3 sW = mat3(gbufferModelViewInverse) * sunV;
    vec3 L = sunUp >= 0.0 ? sW : -sW; // sun by day, moon by night

    float rainK = 1.0 - rainStrength * 0.65;

    // ambient sky light (linear values, converted to gamma in the fragment shader)
    vec3 ambDay = vec3(0.34, 0.42, 0.58);
    vec3 ambNight = vec3(0.012, 0.018, 0.040);
    vec3 ambSet = vec3(0.36, 0.27, 0.30) * day;
    ambCol = mix(ambNight, ambDay, day);
    ambCol = mix(ambCol, ambSet, dusk * 0.45);
    ambCol = mix(ambCol, vec3(dot(ambCol, vec3(0.333))), rainStrength * 0.5);

    // direct light: warm sun, dim blue moon
    vec3 sunDay = mix(vec3(1.0, 0.50, 0.22), vec3(1.0, 0.92, 0.78), smoothstep(0.0, 0.5, sunUp));
    vec3 moonC = vec3(0.030, 0.042, 0.090);
    sunCol = mix(moonC, sunDay * 0.85, day) * rainK * rainK;

    sunDiff = clamp(dot(nW, L), 0.0, 1.0) * smoothstep(0.0, 0.15, abs(sunUp));

    // cheap directional shading: top bright, bottom dark, east/west a bit darker
    ambShade = (0.62 + 0.38 * (nW.y * 0.5 + 0.5)) * (1.0 - 0.12 * abs(nW.x));
}

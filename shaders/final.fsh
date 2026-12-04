#version 120
// Cheap bloom (4 wide taps), sharpen (4 taps), exposure, filmic tonemap, colour grade, saturation, vignette.
// Lighting is already in gamma space.
#include "/lib/settings.glsl"

uniform sampler2D colortex0;
uniform float viewWidth;
uniform float viewHeight;

varying vec2 texcoord;

vec3 aces(vec3 x) {
    return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
}

// only the bright part of a tap contributes to the bloom
vec3 brightPart(vec3 c) {
    float m = max(c.r, max(c.g, c.b));
    return c * smoothstep(0.75, 1.1, m);
}

void main() {
    vec3 c = texture2D(colortex0, texcoord).rgb;
    vec2 px = 1.0 / vec2(viewWidth, viewHeight);

#ifdef SHARPEN
    vec3 n = texture2D(colortex0, texcoord + vec2(px.x, 0.0)).rgb
           + texture2D(colortex0, texcoord - vec2(px.x, 0.0)).rgb
           + texture2D(colortex0, texcoord + vec2(0.0, px.y)).rgb
           + texture2D(colortex0, texcoord - vec2(0.0, px.y)).rgb;
    c += (c - n * 0.25) * SHARPEN_STRENGTH * 1.5;
    c = max(c, vec3(0.0));
#endif

#ifdef BLOOM
    vec2 o = px * 7.0; // diagonal taps, wide enough to read as a soft halo
    vec3 b = brightPart(texture2D(colortex0, texcoord + vec2(o.x, o.y)).rgb)
           + brightPart(texture2D(colortex0, texcoord + vec2(-o.x, o.y)).rgb)
           + brightPart(texture2D(colortex0, texcoord + vec2(o.x, -o.y)).rgb)
           + brightPart(texture2D(colortex0, texcoord + vec2(-o.x, -o.y)).rgb);
    c += b * 0.25 * BLOOM_STRENGTH;
#endif

    c *= EXPOSURE;
    c = mix(c, aces(c), TONEMAP_STRENGTH);

    float l = dot(c, vec3(0.299, 0.587, 0.114));

#ifdef COLOR_GRADE
    // warm highlights, slightly cool shadows
    c *= mix(vec3(0.95, 0.99, 1.06), vec3(1.05, 1.0, 0.93), smoothstep(0.1, 0.8, l));
#endif

    c = mix(vec3(l), c, SATURATION);

    vec2 d = texcoord - 0.5;
    c *= 1.0 - VIGNETTE * smoothstep(0.35, 1.0, length(d) * 1.4142);

    gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}

// Lite Shader Pack N5000 - shared options (included by every program)

// ---- Lighting
#define TORCH_WARMTH 0.6 // [0.0 0.2 0.4 0.6 0.8 1.0]
#define TORCH_INTENSITY 1.0 // [0.6 0.8 1.0 1.2 1.5]
#define GLOW_STRENGTH 0.25 // [0.0 0.15 0.25 0.4]
#define AO
#define AO_STRENGTH 0.5 // [0.25 0.5 0.75 1.0]

// ---- Shadows (OFF by default, they are the most expensive thing in the pack)
//#define SHADOWS
#define SHADOW_RES 1024 // [512 1024 1536 2048]
#define SHADOW_DIST 48.0 // [32.0 48.0 64.0 96.0]
#define SHADOW_QUALITY 1 // [1 4]

// ---- World
#define FOG_DENSITY 1.0 // [0.0 0.5 1.0 1.5 2.0 3.0]
#define WAVING_FOLIAGE
#define WAVE_STRENGTH 1.0 // [0.5 1.0 1.5 2.0]
#define WATER_OPACITY 0.6 // [0.4 0.5 0.6 0.7 0.8]

// ---- Post processing
#define FXAA
#define SHARPEN
#define SHARPEN_STRENGTH 0.25 // [0.1 0.25 0.4 0.6]
#define EXPOSURE 1.0 // [0.8 0.9 1.0 1.10 1.2 1.3]
#define TONEMAP_STRENGTH 0.60 // [0.0 0.3 0.6 1.0]
#define SATURATION 1.10 // [0.8 0.9 1.0 1.10 1.2 1.3]
#define VIGNETTE 0.20 // [0.0 0.1 0.20 0.3 0.4]


// ---- Engine constants (read by OptiFine / Iris)
// With SHADOWS off the shadow map is shrunk to almost nothing so the shadow pass costs ~0.
#ifdef SHADOWS
const int shadowMapResolution = SHADOW_RES;
const float shadowDistance = SHADOW_DIST;
#else
const int shadowMapResolution = 64;
const float shadowDistance = 1.0;
#endif
const bool shadowHardwareFiltering = true;
const float sunPathRotation = 20.0;
const float ambientOcclusionLevel = 1.0;


// ---- "Reimagined" look (all cheap)
#define ALBEDO_VIBRANCE 1.15 // [1.0 1.1 1.15 1.25 1.35]
#define SKY_VIBRANCE 1.25 // [1.0 1.1 1.25 1.4 1.6]
#define EMISSIVE_BOOST 1.3 // [1.0 1.15 1.3 1.5 1.8]
#define LEAF_TRANSLUCENCY 0.3 // [0.0 0.15 0.3 0.5]
#define WATER_WAVES
#define BLOOM
#define BLOOM_STRENGTH 0.35 // [0.15 0.25 0.35 0.5 0.7]
#define COLOR_GRADE


// Saturation boost used by the sky, fog and block colours (v = 1.0 leaves the colour unchanged)
vec3 vibrance(vec3 c, float v) {
    float l = dot(c, vec3(0.299, 0.587, 0.114));
    return max(mix(vec3(l), c, v), vec3(0.0));
}

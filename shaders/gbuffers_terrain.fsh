#version 120
#include "/lib/settings.glsl"
#include "/lib/light_fragment.glsl"

uniform sampler2D texture;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying vec3 relPos;
varying float isEmissive;
varying float isLeafV;

#ifdef SHADOWS
uniform sampler2DShadow shadowtex0;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
#include "/lib/shadow_common.glsl"

float getShadow(vec3 rel) {
    vec4 sp = shadowProjection * (shadowModelView * vec4(rel, 1.0));
    sp.xyz = distortShadow(sp.xyz);
    sp.xyz = sp.xyz * 0.5 + 0.5;
    sp.z -= 0.0008 + 0.0022 * (1.0 - sunDiff); // more bias at grazing angles
#if SHADOW_QUALITY == 4
    float t = 1.2 / float(SHADOW_RES);
    float s = shadow2D(shadowtex0, vec3(sp.xy + vec2(1.0, 0.5) * t, sp.z)).r
            + shadow2D(shadowtex0, vec3(sp.xy + vec2(-0.5, 1.0) * t, sp.z)).r
            + shadow2D(shadowtex0, vec3(sp.xy + vec2(-1.0, -0.5) * t, sp.z)).r
            + shadow2D(shadowtex0, vec3(sp.xy + vec2(0.5, -1.0) * t, sp.z)).r;
    s *= 0.25;
#else
    float s = shadow2D(shadowtex0, sp.xyz).r; // hardware 2x2 filtering already softens it
#endif
    float fade = smoothstep(SHADOW_DIST * 0.75, SHADOW_DIST * 0.95, length(rel));
    return mix(s, 1.0, fade);
}
#endif

/* DRAWBUFFERS:0 */
void main() {
    vec4 tex = texture2D(texture, texcoord);
    if (tex.a < 0.1) discard;
    // glcolor holds biome tint + vanilla smooth-lighting AO
    vec3 albedo = vibrance(tex.rgb * glcolor.rgb, ALBEDO_VIBRANCE);

    vec2 lm = fixLightmap(lmcoord);
    float shadowK = 1.0;
#ifdef SHADOWS
    if (sunDiff > 0.01 && lm.y > 0.4) shadowK = getShadow(relPos);
#endif
    vec3 light = computeLight(lm, shadowK);

    vec3 color = albedo * light;
    // glow: light sources and pixels at full torch level get a small boost (no bloom pass needed)
    color *= 1.0 + GLOW_STRENGTH * 2.0 * smoothstep(0.85, 1.0, lm.x);

    // leaves: sunlight shines through them even when they are in their own shade
    color += albedo * sunCol * (isLeafV * LEAF_TRANSLUCENCY * lm.y * lm.y);

    // emissive blocks (torches, lava, glowstone...): the bright parts of the texture glow
    float bright = max(albedo.r, max(albedo.g, albedo.b));
    color += albedo * (isEmissive * EMISSIVE_BOOST * smoothstep(0.35, 0.85, bright));

    gl_FragData[0] = vec4(color, tex.a);
}

# Lite Shader Pack N5000

A very light shader pack for Minecraft Java (Iris and OptiFine), written for an Intel UHD Graphics 605 (Pentium Silver N5000) with 8 GB of RAM. It copies the look of Complementary Reimagined (vivid sky with a sun halo, rippling reflective water, glowing light blocks, translucent leaves, warm/cool colour grade, soft bloom) using only cheap tricks. It is its own small pack built from scratch, not a port, and it leaves out what a weak GPU can't afford: real shadows by default, volumetric light, screen-space reflections and PBR textures. The goal is 30+ FPS at 720p with 6 to 8 chunks.

**Not tested in game.** It was written without a way to compile or run it. If a shader fails to compile, Iris or OptiFine shows the error in the log. Send it to me and I will fix it.

## What it does

| Pass | What it costs |
|---|---|
| Terrain, entities, hand, particles | One texture read. Vanilla lightmap with a warm torch tint and cool sky tint, a cheap sun/moon term and directional shading. No normal or specular maps. |
| Foliage | Waving leaves and plants, computed in the vertex shader only. |
| Water | Procedural ripples (math only), sky reflection, sun/moon glint and fresnel. No refraction and no screen-space reflections. |
| Sky | Saturated gradient with sun/moon halo, computed in code with no texture read. Vanilla sun, moon, stars and clouds. |
| Emissive blocks | Torches, lava, glowstone, lanterns and similar glow. Leaves let sunlight through. |
| Shadows | Off by default. When off, the shadow map shrinks to 64x64 and nothing is drawn into it. |
| composite | Depth AO (4 depth reads) and fog. |
| composite1 | FXAA-lite. 5 reads on flat areas, 9 on edges. |
| final | Cheap bloom (4 reads), sharpen (4 reads), filmic tonemap, warm/cool grade, saturation, vignette. |

The torch glow is applied while shading terrain, and the bloom is a 4-tap blur in the last pass, so there is no extra buffer. If you need more FPS, switch to the `Fastest` profile, or turn off bloom, water ripples and sharpen first.

## Install (Windows)

1. Download `LiteShaderN5000.zip` from the latest run in the repository's Actions tab (artifact `LiteShaderN5000`). Unzip the artifact once to get the pack zip. Do not unzip the pack itself.
2. Put `LiteShaderN5000.zip` in `%appdata%\.minecraft\shaderpacks`.
3. In Minecraft open Options > Video Settings > Shader Packs and pick it. With Iris the button is in Video Settings too.
4. Open Shader Pack Settings. The profile is `Low (N5000 default)`. `Medium` turns shadows on.

You can also zip the `shaders` folder yourself. `shaders` must be at the top level of the zip.

## Recommended Minecraft settings for this GPU

- Use Iris with Sodium (Fabric). It gives a big FPS gain over OptiFine on Intel graphics.
- Render distance 6 to 8, simulation distance 5.
- Graphics Fast (fancy graphics off), clouds Fast, smooth lighting On, biome blend 1 to 3, particles Decreased or Minimal, entity shadows Off.
- Play in a 1280x720 window.
- In the launcher give Minecraft 3 to 4 GB of RAM (JVM argument `-Xmx3G` or `-Xmx4G`). Do not go above 4 GB on 8 GB of RAM.
- Set the Windows power plan to Best Performance and plug the laptop in.
- Keep the Intel graphics drivers up to date.

## Options

Torch warmth and intensity, light glow, emissive blocks, leaf translucency, AO and strength, shadows (off), shadow resolution, distance and taps, fog density, waving foliage and strength, water opacity and ripples, block and sky vibrance, colour grade, bloom and strength, exposure, tonemap strength, saturation, vignette, FXAA, sharpen and strength. If the game stutters, turn off bloom, AO, water ripples and sharpen first. Shadows are the most expensive option by far, so keep them off or try them at 6 chunks and 512 resolution.

## Block IDs

`shaders/block.properties` marks leaves (10001), plants (10002), water (10003) and glowing blocks (10004). Add block names there to make them wave or glow. In newer versions grass is `short_grass`, and both names are listed.

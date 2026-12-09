import Foundation

enum WallpaperShadersPart2 {
    static let source: String = #"""

// ============================================================================
// 5. ZEN MARBLE INK FLOW (Interactive brush-swirl marbling + molten gold glow)
// ============================================================================
fragment float4 wallpaper_zen_ink(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 rawP = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float2 vel = u.mousePhysics.xy;
    float t = u.time * 0.13;

    // Calligraphy brush stirring the liquid suminagashi ink & gold veins
    float2 brushWarp = lw_vortex_warp(rawP, mp, vel, energy, react, 0.36, 1.75);
    float2 p = (rawP + brushWarp) * 1.7;

    float2 z = p + float2(u.seed * 0.35, -u.seed * 0.25);
    for (int i = 1; i <= 5; i++) {
        float fi = float(i);
        z.x += 0.34 / fi * sin(fi * 2.1 * z.y + t * (0.9 + fi * 0.15) + 1.4 * fi);
        z.y += 0.34 / fi * cos(fi * 2.1 * z.x - t * (0.8 + fi * 0.12) + 2.1 * fi);
    }

    float swirl = lw_fbm(z * 1.15 + float2(t * 0.15, -t * 0.1), 5);
    float bands = sin((z.x * 1.9 + z.y * 1.3 + swirl * 4.2) * 1.6);
    float fineBands = sin((z.x * 4.2 - z.y * 3.1 + swirl * 6.5) * 1.4);

    float3 sumiBlack = u.colorA.rgb * 0.18;
    float3 indigoInk = u.colorA.rgb * 0.65;
    float3 mistSlate = mix(u.colorA.rgb, u.colorC.rgb, 0.55);
    float3 warmIvory = u.colorC.rgb * 1.05;
    float3 kintsugiGold = u.colorB.rgb * 1.25;

    float t1 = smoothstep(-0.75, 0.75, bands);
    float t2 = smoothstep(-0.2, 0.88, fineBands * 0.5 + swirl * 0.7);

    float3 col = mix(sumiBlack, indigoInk, smoothstep(0.0, 0.45, t1));
    col = mix(col, mistSlate, smoothstep(0.42, 0.78, t1));
    col = mix(col, warmIvory, smoothstep(0.74, 0.96, t1 * 0.82 + t2 * 0.28) * 0.78);

    float distM = length(rawP - mp);
    float goldWake = exp(-distM * 4.2) * react * (0.35 + 0.75 * energy);
    float veinMask = smoothstep(0.095 + goldWake * 0.08, 0.015, abs(bands - 0.12)) * smoothstep(0.22, 0.68, swirl);
    float fineGold = smoothstep(0.055, 0.008, abs(fineBands + 0.35)) * smoothstep(0.45, 0.82, swirl) * 0.65;
    float veinShimmer = 0.85 + 0.35 * sin(z.x * 5.0 + z.y * 4.0 + u.time * 0.8) + goldWake * 0.65;
    col = mix(col, kintsugiGold * veinShimmer, clamp(veinMask + fineGold, 0.0, 1.0) * 0.92);

    float paper = (lw_noise(uv * u.resolution * 0.25) - 0.5) * 0.008;
    col += paper;

    return lw_finalize(col, uv, u, 0.16);
}

// ============================================================================
// 6. SYNTHWAVE HORIZON (Interactive steering tilt + laser shockwave grid)
// ============================================================================
fragment float4 wallpaper_synthwave_horizon(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 rawP = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float t = u.time;

    // Subtle cockpit banking roll & lateral steering as cursor moves across horizon
    float bankAngle = -mp.x * 0.065 * react;
    float2 p = lw_rot(bankAngle) * rawP;
    float2 m = mp * 0.22 * react;

    float horizonY = -0.05 - mp.y * 0.08 * react;
    float3 col = float3(0.0);

    if (p.y >= horizonY) {
        float skyT = clamp((p.y - horizonY) / 0.58, 0.0, 1.0);
        float3 horizonGlow = u.colorA.rgb * 1.05;
        float3 midViolet = mix(u.colorA.rgb * 0.35, u.colorB.rgb * 0.25, 0.45) + float3(0.10, 0.02, 0.22);
        float3 zenithNight = float3(0.022, 0.016, 0.082);

        col = mix(horizonGlow, midViolet, smoothstep(0.0, 0.45, skyT));
        col = mix(col, zenithNight, smoothstep(0.38, 1.0, skyT));

        float2 sg = floor((p + m * 0.2) * 75.0);
        float2 sl = fract((p + m * 0.2) * 75.0) - 0.5;
        float sr = lw_hash21(sg + u.seed);
        if (sr > 0.962) {
            float star = smoothstep(0.11, 0.0, length(sl - (lw_hash22(sg + 4.0) - 0.5) * 0.45));
            float tw = 0.65 + 0.35 * sin(t * 2.5 + sr * 40.0);
            col += float3(0.85, 0.92, 1.0) * star * tw * smoothstep(0.25, 0.72, skyT);
        }

        float2 sunCenter = float2(m.x * 0.85, horizonY + 0.21);
        float2 sp = p - sunCenter;
        float sunRadius = 0.22;
        float sunDist = length(sp);

        col += u.colorA.rgb * exp(-sunDist * 3.8) * (0.55 + 0.25 * energy * react);

        if (sunDist < sunRadius) {
            float sunGrad = clamp((sp.y + sunRadius) / (2.0 * sunRadius), 0.0, 1.0);
            float3 sunBot = u.colorA.rgb * 1.25;
            float3 sunMid = mix(u.colorA.rgb, u.colorC.rgb, 0.55) * 1.32;
            float3 sunTop = u.colorC.rgb * 1.42;
            float3 sunCol = mix(sunBot, sunMid, smoothstep(0.0, 0.55, sunGrad));
            sunCol = mix(sunCol, sunTop, smoothstep(0.45, 1.0, sunGrad));

            float slicePhase = fract((sp.y - t * 0.025) * 28.0);
            float sliceWidth = mix(0.46, 0.0, smoothstep(0.05, 0.55, sunGrad));
            float sliceMask = smoothstep(sliceWidth, sliceWidth + 0.08, slicePhase);
            float edge = smoothstep(sunRadius, sunRadius - 0.004, sunDist);
            col = mix(col, sunCol, edge * sliceMask);
        }

        float mx = p.x * 2.4 + m.x * 1.35 + u.seed * 0.8;
        float valley = smoothstep(0.10, 0.55, abs(p.x - m.x * 0.4));
        float mtnHeight = horizonY + (0.025 + valley * 0.16) * (0.45 + 0.55 * lw_ridged_fbm(float2(mx * 1.8 + 2.3, 1.7), 4));
        if (p.y < mtnHeight) {
            float rim = smoothstep(0.012, 0.0, mtnHeight - p.y);
            float3 mtnBody = float3(0.032, 0.014, 0.075);
            float wire = smoothstep(0.92, 0.99, abs(sin(mx * 14.0 + p.y * 28.0))) * 0.16;
            col = mtnBody + u.colorA.rgb * (rim * 1.15 + wire);
        }
    } else {
        float depth = max(horizonY - p.y, 0.004);
        float z = 0.28 / depth;
        float x = (p.x + m.x * 1.25) * z;

        float gridX = abs(fract(x * 1.35 + 0.5) - 0.5);
        float gridZ = abs(fract(z * 0.85 - t * (1.15 + 0.35 * energy * react)) - 0.5);

        float lineWidthX = clamp(0.018 * z * 0.35 + 0.014, 0.012, 0.12);
        float lineWidthZ = clamp(0.016 * z * 0.25 + 0.012, 0.012, 0.12);

        float lx = smoothstep(lineWidthX, 0.0, gridX);
        float lz = smoothstep(lineWidthZ, 0.0, gridZ);
        float grid = max(lx, lz);
        float gridGlow = exp(-gridX * 14.0) * 0.35 + exp(-gridZ * 14.0) * 0.35;

        // Neon shockwave pulse surging across the highway beneath the cursor!
        float distM = length(rawP - mp);
        float cursorPulse = exp(-distM * 4.5) * react * (0.85 + 0.95 * energy);
        float pulseRing = exp(-abs(distM - fract(t * 0.9) * 0.45) * 28.0) * energy * react;

        float distFade = exp(-depth * 0.6) * smoothstep(0.0, 0.035, depth);
        float3 groundBase = mix(u.colorA.rgb * 0.12, float3(0.018, 0.010, 0.055), smoothstep(0.0, 0.35, depth));
        float3 gridCol = mix(u.colorB.rgb * 1.25, u.colorA.rgb * 1.15, smoothstep(0.08, 0.42, depth));

        float centerReflect = exp(-abs(p.x - m.x * 0.6) * 6.5) * exp(-depth * 3.2);
        col = groundBase + gridCol * (grid * (1.1 + cursorPulse) + gridGlow * (0.45 + cursorPulse * 0.6)) * distFade;
        col += u.colorA.rgb * centerReflect * 0.58;
        col += u.colorB.rgb * 1.35 * pulseRing * grid * 0.85;
    }

    float horizonLine = exp(-abs(p.y - horizonY) * 95.0);
    col += mix(u.colorA.rgb, u.colorB.rgb, 0.45) * 1.25 * horizonLine * (0.85 + 0.35 * energy * react);

    return lw_finalize(col, uv, u, 0.18);
}

// ============================================================================
// 7. PRISM CAUSTICS (Interactive studio spotlight refracting through fluted glass)
// ============================================================================
static inline float lw_prism_arc(float2 p, float t, float shift) {
    float acc = 0.0;
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        float yCurve = sin(p.x * (1.3 + fi * 0.45) + t * (0.45 + fi * 0.12) + fi * 1.7 + shift) * 0.24
                     + cos(p.x * (2.2 - fi * 0.3) - t * 0.32 + fi * 2.3) * 0.10;
        float d = abs(p.y - yCurve + (fi - 1.5) * 0.11);
        acc += exp(-d * 10.5) * (0.65 + 0.35 * sin(p.x * 2.5 + t + fi));
    }
    return acc;
}

fragment float4 wallpaper_prism_caustics(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float t = u.time * 0.55;

    float ribFreq = 44.0 + u.params.x * 26.0;
    float ribPhase = p.x * ribFreq;
    float rib = sin(ribPhase);
    float ribSlope = cos(ribPhase);

    // Chromatic dispersion shifts strongly with cursor beam position!
    float2 q = p + float2(ribSlope * 0.018, rib * 0.008) - mp * 0.32 * react;
    q = lw_rot(-0.18 + u.params.y * 0.4 + mp.x * 0.22 * react) * q;

    float disp = 0.042 + 0.025 * energy * react;
    float rVal = lw_prism_arc(q + float2(disp,  0.022), t + u.seed,  0.18);
    float gVal = lw_prism_arc(q,                        t + u.seed,  0.00);
    float bVal = lw_prism_arc(q - float2(disp,  0.022), t + u.seed, -0.18);

    // Movable prismatic spotlight right behind the fluted glass at the cursor!
    float2 dR = (p + float2(ribSlope * 0.024 + 0.032, 0.0)) - mp;
    float2 dG = (p + float2(ribSlope * 0.024,         0.0)) - mp;
    float2 dB = (p + float2(ribSlope * 0.024 - 0.032, 0.0)) - mp;
    float spotR = exp(-length(dR * float2(1.0, 1.4)) * 4.2);
    float spotG = exp(-length(dG * float2(1.0, 1.4)) * 4.2);
    float spotB = exp(-length(dB * float2(1.0, 1.4)) * 4.2);
    float3 cursorSpectrum = (u.colorA.rgb * spotR + mix(u.colorA.rgb, u.colorB.rgb, 0.5) * spotG + u.colorB.rgb * spotB) * react * (0.72 + 0.55 * energy);

    float3 spectrum = float3(0.0);
    spectrum += u.colorA.rgb * 1.25 * rVal * 0.65;
    spectrum += mix(u.colorA.rgb, u.colorB.rgb, 0.5) * 1.20 * gVal * 0.55;
    spectrum += u.colorB.rgb * 1.25 * bVal * 0.68;
    spectrum += cursorSpectrum;

    float3 base = u.colorC.rgb * 0.22 + float3(0.012, 0.015, 0.028);
    float fluteHighlight = pow(max(rib * 0.5 + 0.5, 0.0), 6.0);
    float3 col = base + spectrum * (0.78 + 0.38 * fluteHighlight);
    col += (spectrum * 0.45 + float3(0.12, 0.15, 0.22)) * pow(max(ribSlope, 0.0), 12.0) * 0.38;

    return lw_finalize(col, uv, u, 0.18);
}

// ============================================================================
// 8. VOLCANIC / PLASMA EMBER DRIFT (Interactive updraft vortex & ember flare)
// ============================================================================
fragment float4 wallpaper_ember_drift(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 rawP = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float2 vel = u.mousePhysics.xy;
    float t = u.time * 0.45;

    // Cursor swirls embers and fans molten heat brighter where you sweep!
    float2 swirlWake = lw_vortex_warp(rawP, mp, vel, energy, react, 0.34, 1.45);
    float2 p = rawP + swirlWake;
    float distM = length(rawP - mp);
    float fanGlow = exp(-distM * 3.8) * react * (0.45 + 0.95 * energy);

    float heat = lw_fbm(float2(p.x * 2.2 + u.seed, p.y * 1.8 - t * 0.55), 5);
    float heat2 = lw_fbm(float2(p.x * 3.8 - t * 0.25, p.y * 2.6 - t * 0.85), 4);

    float bottomGlow = pow(clamp(1.0 - uv.y, 0.0, 1.0), 1.9);
    float3 col = u.colorC.rgb * 0.35 + float3(0.012, 0.008, 0.010);
    col += u.colorB.rgb * 0.65 * bottomGlow * (0.55 + 0.85 * heat);
    col += u.colorA.rgb * 0.95 * pow(bottomGlow, 2.3) * heat2 * 1.15;
    col += mix(u.colorB.rgb, u.colorA.rgb, 0.65) * fanGlow * (0.55 + 0.75 * heat);

    float smoke = smoothstep(0.32, 0.78, heat * 0.7 + heat2 * 0.3);
    col = mix(col, col * 0.48 + u.colorB.rgb * 0.14, smoke * smoothstep(0.12, 0.85, uv.y) * 0.55);

    for (int layer = 0; layer < 4; layer++) {
        float fl = float(layer);
        float scale = 5.5 + fl * 4.5;
        float speedY = 0.38 + fl * 0.22;
        float sway = sin(uv.y * (3.5 + fl) + t * 0.9 + fl * 2.1) * 0.18;

        float2 ep = (p + float2(sway, -t * speedY * 0.45)) * scale;
        float2 id = floor(ep);
        float2 gv = fract(ep) - 0.5;

        for (int oy = -1; oy <= 1; oy++) {
            for (int ox = -1; ox <= 1; ox++) {
                float2 cell = id + float2(float(ox), float(oy));
                float rnd = lw_hash21(cell + fl * 41.7 + u.seed * 7.0);
                if (rnd < 0.72) continue;

                float2 j = (lw_hash22(cell * 1.91 + fl * 13.3) - 0.5) * 0.68;
                j.x += sin(t * (1.8 + rnd * 2.0) + rnd * 30.0) * 0.16;
                float2 d = gv - float2(float(ox), float(oy)) - j;
                d.y *= 0.72;
                float dist = length(d);

                float flicker = 0.55 + 0.45 * sin(t * (4.0 + rnd * 8.0) + rnd * 50.0);
                float size = mix(0.055, 0.022, fl / 3.0) * (0.6 + 0.8 * rnd) * (1.0 + fanGlow * 0.45);
                float core = smoothstep(size, size * 0.12, dist);
                float halo = exp(-dist * (9.5 + fl * 2.0)) * 0.55;

                float temp = clamp(1.15 - uv.y * 0.75 + rnd * 0.25 + fanGlow * 0.4, 0.0, 1.0);
                float3 sparkCol = mix(u.colorB.rgb * 1.25, mix(u.colorA.rgb * 1.35, float3(1.45, 1.35, 1.05), 0.35), temp);
                float depthFade = 1.0 - fl * 0.16;
                col += sparkCol * (core * 1.15 + halo) * flicker * depthFade * (1.0 + fanGlow * 0.85);
            }
        }
    }

    return lw_finalize(col, uv, u, 0.22);
}

// ============================================================================
// 9. DIGITAL RAIN (Interactive cursor decryption scanner & glyph surge)
// ============================================================================
static inline float lw_glyph_mask(float2 cellUV, float seed) {
    float2 g = floor(cellUV * float2(4.0, 5.0));
    float2 local = fract(cellUV * float2(4.0, 5.0));

    if (cellUV.x < 0.14 || cellUV.x > 0.86 || cellUV.y < 0.10 || cellUV.y > 0.90) {
        return 0.0;
    }

    float sym = lw_hash11(seed * 7.1) > 0.45 ? abs(g.x - 1.5) : g.x;
    float bit = lw_hash21(float2(sym + floor(seed * 19.0), g.y + floor(seed * 31.0)));
    float stroke = step(0.46, bit);
    float box = step(0.14, local.x) * step(local.x, 0.86) * step(0.14, local.y) * step(local.y, 0.86);
    return stroke * box;
}

fragment float4 wallpaper_digital_rain(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float2 m = mp * 0.08 * react;
    float t = u.time;

    float distM = length(p - mp);
    float scanAura = exp(-distM * 4.5) * react * (0.75 + 0.85 * energy);
    float scanRing = exp(-abs(distM - (0.14 + 0.08 * energy)) * 38.0) * react * (0.35 + 0.65 * energy);

    float3 col = u.colorC.rgb * 0.32 + float3(0.005, 0.008, 0.010);
    col += u.colorB.rgb * 0.12 * exp(-length(p) * 1.8);
    col += u.colorA.rgb * 0.22 * scanAura;

    for (int layer = 0; layer < 3; layer++) {
        float fl = float(layer);
        float cols = (layer == 0) ? 44.0 : ((layer == 1) ? 68.0 : 96.0);
        float rows = cols / max(u.aspect, 0.5) * 0.58;

        // Subtle radial lens wave on glyph grid near cursor
        float2 rippleUV = (p - mp) * exp(-distM * 7.0) * 0.014 * react;
        float2 luv = uv + rippleUV + m * (0.35 + fl * 0.35);
        float2 grid = float2(luv.x * cols, luv.y * rows);
        float2 cellID = floor(grid);
        float2 cellUV = fract(grid);

        float colSeed = lw_hash11(cellID.x * 13.7 + fl * 71.3 + u.seed * 7.0);
        float dropSpeed = (2.6 + colSeed * 4.8) * (1.0 - fl * 0.22);
        float trailLen = 10.0 + lw_hash11(cellID.x * 5.3 + fl * 19.0) * 14.0;

        float streamPos = lw_mod(rows - cellID.y - t * dropSpeed + colSeed * 90.0, rows + trailLen);
        float trail = clamp(1.0 - streamPos / trailLen, 0.0, 1.0);
        float isActive = step(0.0, streamPos) * step(streamPos, trailLen);
        float isHead = smoothstep(1.6, 0.0, streamPos);

        // Glyphs near cursor rapidly decrypt & flare bright white-hot!
        float mutateRate = (3.5 + colSeed * 5.0) + scanAura * 14.0;
        float charTime = floor(t * mutateRate + lw_hash21(cellID + fl * 17.0) * 12.0);
        float glyphSeed = lw_hash21(cellID + float2(charTime * 0.37, fl * 23.0 + u.seed));
        float glyph = lw_glyph_mask(cellUV, glyphSeed);

        float brightness = max(pow(trail, 2.2) * isActive, scanAura * 0.85 * (layer == 0 ? 1.0 : 0.4));
        float depthWeight = (layer == 0) ? 1.0 : ((layer == 1) ? 0.52 : 0.25);

        float3 tailCol = mix(u.colorB.rgb * 1.15, u.colorA.rgb * 1.15, trail);
        float3 headCol = mix(u.colorA.rgb, float3(1.38, 1.45, 1.42), 0.70);

        float3 charColor = mix(tailCol, headCol, clamp(isHead + scanAura * 0.85, 0.0, 1.0));
        col += charColor * glyph * (brightness * 0.95 + isHead * 0.95) * depthWeight;

        float headGlow = exp(-abs(streamPos) * 0.45) * isActive * depthWeight;
        col += u.colorA.rgb * 0.28 * headGlow * 0.32;
    }

    col += mix(u.colorA.rgb, float3(1.3, 1.4, 1.4), 0.5) * scanRing * 0.55;

    float scan = 0.96 + 0.04 * sin(uv.y * u.resolution.y * 0.8);
    col *= scan;

    return lw_finalize(col, uv, u, 0.20);
}

"""#
}

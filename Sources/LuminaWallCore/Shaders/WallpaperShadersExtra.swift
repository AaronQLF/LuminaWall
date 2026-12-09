import Foundation

enum WallpaperShadersExtra {
    static let source: String = #"""

// ============================================================================
// EXTRA 1: GARGANTUA BLACK HOLE (Interactive orbital tilt & gravitational flare)
// ============================================================================
fragment float4 wallpaper_black_hole(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float t = u.time * 0.45;

    // Cursor dynamically tilts the accretion plane & shifts camera orbit!
    float tilt = -0.18 + u.params.x * 0.35 + mp.x * 0.42 * react;
    float2 cp = lw_rot(tilt) * (p - mp * 0.22 * react);
    float r = length(cp);
    float eventR = 0.19;

    // Secondary subtle gravitational micro-lensing around cursor
    float2 dCursor = p - mp;
    float distCursor = length(dCursor);
    float2 microLens = dCursor * exp(-distCursor * 6.0) * 0.08 * react;

    float2 lensed = (cp + microLens) * (1.0 + (eventR * eventR * 1.45) / max(r * r, 0.015));
    float3 col = float3(0.006, 0.006, 0.014);

    float2 sg = floor(lensed * 56.0);
    float2 sl = fract(lensed * 56.0) - 0.5;
    float sr = lw_hash21(sg + u.seed * 7.0);
    if (sr > 0.945 && r > eventR) {
        float tw = 0.65 + 0.35 * sin(t * 3.0 + sr * 50.0);
        col += mix(float3(0.85, 0.92, 1.0), u.colorA.rgb, 0.3) * smoothstep(0.11, 0.0, length(sl)) * tw * 0.85;
    }

    float diskThickness = 0.065 + 0.035 * abs(mp.y) * react;
    float diskY = abs(cp.y) / max(diskThickness + 0.18 * smoothstep(eventR, 0.72, abs(cp.x)), 0.02);
    float diskRadial = smoothstep(eventR * 0.92, eventR * 1.25, r) * smoothstep(0.85, 0.24, r);
    float diskAngle = lw_safe_atan2(cp.y, cp.x);
    float swirl = lw_fbm(float2(r * 14.0 - t * 1.4, diskAngle * 2.0 + r * 8.0 - t * 2.2 + u.seed), 5);
    float diskStreaks = lw_ridged_fbm(float2(r * 18.0 - t * 1.8, cp.x * 5.0 + t * 0.9), 4);
    float frontDisk = exp(-diskY * 2.4) * diskRadial * (0.45 + 0.95 * swirl * 0.7 + 0.45 * diskStreaks);

    float archDist = abs(r - (eventR + 0.045 + 0.028 * abs(cp.y) * 2.0));
    float archSwirl = lw_fbm(float2(diskAngle * 3.0 + t * 1.6 + u.seed, r * 14.0), 4);
    float archMask = exp(-archDist * 24.0) * (0.55 + 0.85 * archSwirl) * smoothstep(0.0, 0.18, abs(cp.y) + 0.06);

    float doppler = 0.78 + 0.42 * smoothstep(-0.45, 0.45, -cp.x) + 0.25 * energy * react;
    float3 hotCore = mix(u.colorA.rgb * 1.45, float3(1.5, 1.42, 1.28), 0.55);
    float3 outerPlasma = mix(u.colorB.rgb, u.colorA.rgb, 0.35);

    col += mix(outerPlasma, hotCore, smoothstep(0.3, 1.1, archMask)) * archMask * 1.15 * doppler;
    col += mix(outerPlasma, hotCore, smoothstep(0.25, 1.0, frontDisk)) * frontDisk * 1.35 * doppler;

    float photonRing = exp(-abs(r - eventR) * 65.0) * (1.35 + 0.45 * energy * react);
    col += hotCore * photonRing;

    float shadow = smoothstep(eventR + 0.006, eventR - 0.006, r);
    float frontBandMask = exp(-abs(cp.y) * 32.0) * smoothstep(eventR * 1.35, 0.0, abs(cp.x) * 0.7) * (0.55 + 0.75 * swirl);
    col = mix(col, float3(0.002, 0.002, 0.004), shadow * (1.0 - clamp(frontBandMask, 0.0, 0.92)));
    col += hotCore * frontBandMask * shadow * 1.25 * doppler;

    return lw_finalize(col, uv, u, 0.18);
}

// ============================================================================
// EXTRA 2: SUPERCELL LIGHTNING STORM (Lightning magnetically drawn to cursor!)
// ============================================================================
fragment float4 wallpaper_storm_lightning(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float t = u.time;

    float2 cp = p * float2(1.5, 1.8) + float2(t * 0.06 + u.seed * 2.1, -t * 0.02) - mp * 0.25 * react;
    float c1 = lw_fbm(cp, 5);
    float c2 = lw_fbm(cp * 2.2 + float2(c1 * 1.4, -t * 0.09), 4);
    float cloud = c1 * 0.65 + c2 * 0.35;

    float strikeCycle = floor(t * 0.65 + u.seed);
    float strikeFrac = fract(t * 0.65 + u.seed);
    float autoFlash = exp(-strikeFrac * 7.5) * (0.65 + 0.35 * sin(strikeFrac * 95.0));
    // Moving the mouse fast actively discharges lightning toward your cursor!
    float cursorFlash = clamp(energy * react * 1.15, 0.0, 1.25);
    float flash = max(autoFlash, cursorFlash);

    float sheetFrac = fract(t * 0.42 + 0.55 + u.seed * 0.7);
    float sheetFlash = exp(-sheetFrac * 9.0) * 0.65;

    // Lightning strike X bends magnetically toward the mouse cursor!
    float autoOriginX = (lw_hash11(strikeCycle * 7.13 + u.seed) - 0.5) * 0.95;
    float boltOriginX = mix(autoOriginX, mp.x, clamp(react * 0.85, 0.0, 1.0));
    float jag = (lw_fbm(float2(p.y * 8.5 + strikeCycle * 3.1 + t * 2.2 * energy, 1.4), 4) - 0.5) * 0.24;
    float jag2 = (lw_noise(float2(p.y * 28.0 + floor(t * 14.0), 2.7)) - 0.5) * 0.035;
    float boltX = boltOriginX + jag + jag2 - (p.y - mp.y * react) * 0.14;
    float boltDist = abs(p.x - boltX);

    float branchY = mix(0.05 + (lw_hash11(strikeCycle * 11.7) - 0.5) * 0.25, mp.y + 0.12, clamp(react * 0.7, 0.0, 1.0));
    float branchDir = lw_hash11(strikeCycle * 5.3) > 0.5 ? 1.0 : -1.0;
    float branchX = boltX + max(branchY - p.y, 0.0) * 0.65 * branchDir + (lw_noise(float2(p.y * 22.0, strikeCycle)) - 0.5) * 0.05;
    float branchDist = abs(p.x - branchX);
    float branchMask = step(p.y, branchY) * smoothstep(branchY - 0.42, branchY, p.y);

    float boltCore = exp(-boltDist * 165.0) * flash * smoothstep(-0.48, 0.45, p.y + 0.3);
    float boltGlow = exp(-boltDist * 14.0) * flash * 0.85;
    float branchCore = exp(-branchDist * 185.0) * flash * branchMask * 0.72;

    // Electric plasma corona crackling directly around the cursor when moving
    float distM = length(p - mp);
    float cursorArc = exp(-distM * 8.5) * react * (0.28 + 0.95 * energy);

    float3 darkCloud = u.colorC.rgb * 0.22 + float3(0.012, 0.015, 0.028);
    float3 litCloud  = mix(u.colorB.rgb, u.colorA.rgb, 0.45);
    float cloudIllum = pow(cloud, 1.8) * (0.28 + 0.95 * flash * exp(-abs(p.x - boltOriginX) * 1.4) + sheetFlash * 0.65 + cursorArc * 0.85);

    float3 col = darkCloud + litCloud * cloudIllum;
    col += mix(u.colorA.rgb, float3(1.45, 1.48, 1.65), 0.7) * (boltCore * 1.85 + branchCore * 1.25 + cursorArc * 0.65);
    col += u.colorA.rgb * boltGlow * (0.45 + 0.65 * cloud);

    float horizon = -0.36 + 0.045 * lw_ridged_fbm(float2(p.x * 2.8 + u.seed, 1.0), 3);
    if (p.y < horizon) {
        col = mix(col, float3(0.008, 0.010, 0.018), smoothstep(horizon, horizon - 0.006, p.y));
    }
    float rain = lw_noise(float2((p.x + p.y * 0.14) * 95.0, p.y * 12.0 + t * 18.0));
    col += mix(u.colorA.rgb, float3(0.85, 0.92, 1.0), 0.5) * smoothstep(0.82, 0.96, rain) * (0.08 + 0.22 * flash);

    return lw_finalize(col, uv, u, 0.22);
}

// ============================================================================
// EXTRA 3: HYPERSPACE QUANTUM WARP TUNNEL (Steer the wormhole with your mouse!)
// ============================================================================
fragment float4 wallpaper_quantum_tunnel(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float t = u.time * 0.85;

    // Steer the vanishing point directly toward your cursor!
    float2 steer = mp * 0.62 * react;
    float2 cp = p - steer;
    cp += float2(sin(t * 0.45) * 0.04, cos(t * 0.38) * 0.03);

    float r = max(length(cp), 0.008);
    float angle = lw_safe_atan2(cp.y, cp.x);

    float z = 0.65 / r;
    float twist = angle + z * (0.28 + u.params.x * 0.45 + mp.x * 0.35 * react) + sin(t * 0.35) * 0.4;
    float warpBoost = 1.0 + 0.45 * energy * react;

    float2 tunnelUV = float2(twist / LW_TAU * 6.0, z - t * 1.65 * warpBoost);
    float f1 = lw_fbm(tunnelUV * float2(1.4, 0.65) + float2(u.seed, 0.0), 4);
    float f2 = lw_ridged_fbm(tunnelUV * float2(2.6, 0.95) - float2(0.0, t * 0.65), 4);

    float streaks = pow(clamp(sin(twist * 12.0 + f1 * 4.5) * 0.5 + 0.5, 0.0, 1.0), 4.5);
    float rings = pow(clamp(sin(z * 3.8 - t * 4.2 + f1 * 2.2) * 0.5 + 0.5, 0.0, 1.0), 5.0);

    float starAng = floor((angle + LW_PI) / LW_TAU * 72.0);
    float starAngLocal = fract((angle + LW_PI) / LW_TAU * 72.0) - 0.5;
    float starSeed = lw_hash11(starAng * 9.13 + u.seed * 7.0);
    float starZ = fract(z * 0.28 - t * (0.55 + starSeed * 0.75) * warpBoost + starSeed * 5.0);
    float starStreak = smoothstep(0.14, 0.0, abs(starAngLocal)) * smoothstep(0.0, 0.15, starZ) * smoothstep(0.55, 0.15, starZ);

    float3 col = u.colorC.rgb * 0.16;
    col += u.colorA.rgb * (f2 * 0.85 + streaks * 0.95) * smoothstep(0.02, 0.45, r);
    col += u.colorB.rgb * (f1 * 0.75 + rings * 0.88) * smoothstep(0.02, 0.55, r);
    col += mix(u.colorA.rgb, float3(1.35, 1.40, 1.50), 0.55) * starStreak * smoothstep(0.05, 0.35, r) * (1.25 + 0.5 * energy * react);

    float centerGlow = exp(-r * 6.5);
    col += mix(u.colorA.rgb, float3(1.4, 1.38, 1.5), 0.65) * centerGlow * (1.15 + 0.45 * energy * react);

    return lw_finalize(col, uv, u, 0.20);
}

// ============================================================================
// EXTRA 4: SACRED GEOMETRY KALEIDOSCOPE MANDALA (Cursor morphs symmetry & bloom!)
// ============================================================================
fragment float4 wallpaper_kaleidoscope_dream(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0) * 1.35;
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float t = u.time * 0.32;

    float2 cp = p - mp * 0.28 * react;
    float folds = floor(6.0 + u.params.x * 6.0);
    float seg = LW_TAU / folds;

    float3 col = u.colorC.rgb * 0.14;
    float2 z = cp;
    float morphAngle = mp.x * 0.95 * react;
    float morphBloom = mp.y * 0.14 * react;

    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        float a = lw_safe_atan2(z.y, z.x) + t * (0.18 * (i % 2 == 0 ? 1.0 : -1.0)) + morphAngle * (0.4 + fi * 0.15);
        float r = length(z);
        a = abs(lw_mod(a, seg) - seg * 0.5);
        z = float2(cos(a), sin(a)) * r;

        z = abs(z) - float2(0.24 + 0.06 * sin(t + fi) + morphBloom, 0.18 + 0.05 * cos(t * 0.8 + fi) - morphBloom * 0.6);
        z = lw_rot(0.45 + u.params.y * 0.5 + sin(t * 0.35 + fi) * 0.18 + morphAngle * 0.35) * z;
        z *= 1.32;

        float d1 = abs(length(z) - 0.34);
        float d2 = min(abs(z.x), abs(z.y));
        float ring = exp(-d1 * 18.0);
        float filigree = exp(-d2 * 24.0) * exp(-length(z) * 1.8);

        float3 layerCol = mix(u.colorA.rgb, u.colorB.rgb, fi / 3.0);
        if (i == 3) {
            layerCol = mix(layerCol, float3(1.3, 1.12, 0.72), 0.45);
        }
        col += layerCol * (ring * 0.62 + filigree * 0.45) * (1.0 + 0.45 * energy * react) / (1.0 + fi * 0.22);
    }

    float centerR = length(cp);
    col += mix(u.colorA.rgb, float3(1.35, 1.25, 1.05), 0.45) * exp(-centerR * 5.2) * (0.42 + 0.45 * energy * react);

    return lw_finalize(col, uv, u, 0.18);
}

"""#
}

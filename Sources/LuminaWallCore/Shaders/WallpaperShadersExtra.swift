import Foundation

enum WallpaperShadersExtra {
    static let source: String = #"""

// ============================================================================
// EXTRA 1: GARGANTUA BLACK HOLE & RELATIVISTIC ACCRETION DISK
// ============================================================================
fragment float4 wallpaper_black_hole(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 m = (u.mouse - 0.5) * 0.12;
    float t = u.time * 0.45;

    float2 cp = lw_rot(-0.18 + u.params.x * 0.35) * (p - m * 0.35);
    float r = length(cp);
    float eventR = 0.19;

    // Gravitational lensing bends background starfield radially around the singularity
    float2 lensed = cp * (1.0 + (eventR * eventR * 1.45) / max(r * r, 0.015));
    float3 col = float3(0.006, 0.006, 0.014);

    float2 sg = floor(lensed * 56.0);
    float2 sl = fract(lensed * 56.0) - 0.5;
    float sr = lw_hash21(sg + u.seed * 7.0);
    if (sr > 0.945 && r > eventR) {
        float tw = 0.65 + 0.35 * sin(t * 3.0 + sr * 50.0);
        col += mix(float3(0.85, 0.92, 1.0), u.colorA.rgb, 0.3) * smoothstep(0.11, 0.0, length(sl)) * tw * 0.85;
    }

    // Relativistic Doppler-shifted horizontal accretion disk
    float diskY = abs(cp.y) / max(0.065 + 0.18 * smoothstep(eventR, 0.72, abs(cp.x)), 0.02);
    float diskRadial = smoothstep(eventR * 0.92, eventR * 1.25, r) * smoothstep(0.85, 0.24, r);
    float diskAngle = atan2(cp.y, cp.x);
    float swirl = lw_fbm(float2(r * 14.0 - t * 1.4, diskAngle * 2.0 + r * 8.0 - t * 2.2 + u.seed), 5);
    float diskStreaks = lw_ridged_fbm(float2(r * 18.0 - t * 1.8, cp.x * 5.0 + t * 0.9), 4);
    float frontDisk = exp(-diskY * 2.4) * diskRadial * (0.45 + 0.95 * swirl * 0.7 + 0.45 * diskStreaks);

    // Gravitationally lensed upper & lower Einstein ring arches bending behind the black hole
    float archDist = abs(r - (eventR + 0.045 + 0.028 * abs(cp.y) * 2.0));
    float archSwirl = lw_fbm(float2(diskAngle * 3.0 + t * 1.6 + u.seed, r * 14.0), 4);
    float archMask = exp(-archDist * 24.0) * (0.55 + 0.85 * archSwirl) * smoothstep(0.0, 0.18, abs(cp.y) + 0.06);

    // Doppler beaming: approaching side burns brighter white-gold
    float doppler = 0.78 + 0.42 * smoothstep(-0.45, 0.45, -cp.x);
    float3 hotCore = mix(u.colorA.rgb * 1.45, float3(1.5, 1.42, 1.28), 0.55);
    float3 outerPlasma = mix(u.colorB.rgb, u.colorA.rgb, 0.35);

    col += mix(outerPlasma, hotCore, smoothstep(0.3, 1.1, archMask)) * archMask * 1.15 * doppler;
    col += mix(outerPlasma, hotCore, smoothstep(0.25, 1.0, frontDisk)) * frontDisk * 1.35 * doppler;

    // Razor-sharp glowing photon sphere ring around the shadow
    float photonRing = exp(-abs(r - eventR) * 65.0) * 1.35;
    col += hotCore * photonRing;

    // Pitch-black event horizon shadow (front accretion band crosses IN FRONT of shadow!)
    float shadow = smoothstep(eventR + 0.006, eventR - 0.006, r);
    float frontBandMask = exp(-abs(cp.y) * 32.0) * smoothstep(eventR * 1.35, 0.0, abs(cp.x) * 0.7) * (0.55 + 0.75 * swirl);
    col = mix(col, float3(0.002, 0.002, 0.004), shadow * (1.0 - clamp(frontBandMask, 0.0, 0.92)));
    col += hotCore * frontBandMask * shadow * 1.25 * doppler;

    return lw_finalize(col, uv, u, 0.18);
}

// ============================================================================
// EXTRA 2: SUPERCELL LIGHTNING STORM
// ============================================================================
fragment float4 wallpaper_storm_lightning(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 m = (u.mouse - 0.5) * 0.08;
    float t = u.time;

    // Brooding supercell thunderhead clouds
    float2 cp = p * float2(1.5, 1.8) + float2(t * 0.06 + u.seed * 2.1, -t * 0.02) + m * 0.3;
    float c1 = lw_fbm(cp, 5);
    float c2 = lw_fbm(cp * 2.2 + float2(c1 * 1.4, -t * 0.09), 4);
    float cloud = c1 * 0.65 + c2 * 0.35;

    // Periodic dramatic lightning strike timing
    float strikeCycle = floor(t * 0.65 + u.seed);
    float strikeFrac = fract(t * 0.65 + u.seed);
    float flash = exp(-strikeFrac * 7.5) * (0.65 + 0.35 * sin(strikeFrac * 95.0));
    // Secondary distant sheet-lightning pulse
    float sheetFrac = fract(t * 0.42 + 0.55 + u.seed * 0.7);
    float sheetFlash = exp(-sheetFrac * 9.0) * 0.65;

    // Jagged branching lightning bolt SDF
    float boltOriginX = (lw_hash11(strikeCycle * 7.13 + u.seed) - 0.5) * 0.95;
    float jag = (lw_fbm(float2(p.y * 8.5 + strikeCycle * 3.1, 1.4), 4) - 0.5) * 0.24;
    float jag2 = (lw_noise(float2(p.y * 28.0 + strikeCycle * 9.0, 2.7)) - 0.5) * 0.035;
    float boltX = boltOriginX + jag + jag2 - p.y * 0.18;
    float boltDist = abs(p.x - boltX);

    // Forked branch splitting off mid-bolt
    float branchY = 0.05 + (lw_hash11(strikeCycle * 11.7) - 0.5) * 0.25;
    float branchDir = lw_hash11(strikeCycle * 5.3) > 0.5 ? 1.0 : -1.0;
    float branchX = boltX + max(branchY - p.y, 0.0) * 0.65 * branchDir + (lw_noise(float2(p.y * 22.0, strikeCycle)) - 0.5) * 0.05;
    float branchDist = abs(p.x - branchX);
    float branchMask = step(p.y, branchY) * smoothstep(branchY - 0.42, branchY, p.y);

    float boltCore = exp(-boltDist * 165.0) * flash * smoothstep(-0.48, 0.45, p.y + 0.3);
    float boltGlow = exp(-boltDist * 14.0) * flash * 0.85;
    float branchCore = exp(-branchDist * 185.0) * flash * branchMask * 0.72;

    // Storm sky & backlit clouds reacting to lightning strikes
    float3 darkCloud = u.colorC.rgb * 0.22 + float3(0.012, 0.015, 0.028);
    float3 litCloud  = mix(u.colorB.rgb, u.colorA.rgb, 0.45);
    float cloudIllum = pow(cloud, 1.8) * (0.28 + 0.95 * flash * exp(-abs(p.x - boltOriginX) * 1.4) + sheetFlash * 0.65);

    float3 col = darkCloud + litCloud * cloudIllum;
    col += mix(u.colorA.rgb, float3(1.45, 1.48, 1.65), 0.7) * (boltCore * 1.85 + branchCore * 1.25);
    col += u.colorA.rgb * boltGlow * (0.45 + 0.65 * cloud);

    // Distant horizon silhouette & falling storm rain streaks
    float horizon = -0.36 + 0.045 * lw_ridged_fbm(float2(p.x * 2.8 + u.seed, 1.0), 3);
    if (p.y < horizon) {
        col = mix(col, float3(0.008, 0.010, 0.018), smoothstep(horizon, horizon - 0.006, p.y));
    }
    float rain = lw_noise(float2((p.x + p.y * 0.14) * 95.0, p.y * 12.0 + t * 18.0));
    col += mix(u.colorA.rgb, float3(0.85, 0.92, 1.0), 0.5) * smoothstep(0.82, 0.96, rain) * (0.08 + 0.22 * flash);

    return lw_finalize(col, uv, u, 0.22);
}

// ============================================================================
// EXTRA 4: HYPERSPACE QUANTUM WARP TUNNEL
// ============================================================================
fragment float4 wallpaper_quantum_tunnel(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 m = (u.mouse - 0.5) * 0.25;
    float t = u.time * 0.85;

    float2 cp = p - m * 0.55;
    // Slight organic tunnel curvature sway
    cp += float2(sin(t * 0.45) * 0.06, cos(t * 0.38) * 0.04);

    float r = max(length(cp), 0.008);
    float angle = atan2(cp.y, cp.x);

    // Classic 3D cylindrical tunnel depth mapping z = 1 / r
    float z = 0.65 / r;
    float twist = angle + z * (0.28 + u.params.x * 0.45) + sin(t * 0.35) * 0.4;

    float2 tunnelUV = float2(twist / LW_TAU * 6.0, z - t * 1.65);
    float f1 = lw_fbm(tunnelUV * float2(1.4, 0.65) + float2(u.seed, 0.0), 4);
    float f2 = lw_ridged_fbm(tunnelUV * float2(2.6, 0.95) - float2(0.0, t * 0.65), 4);

    // High-speed longitudinal warp light filaments
    float streaks = pow(clamp(sin(twist * 12.0 + f1 * 4.5) * 0.5 + 0.5, 0.0, 1.0), 4.5);
    float rings = pow(clamp(sin(z * 3.8 - t * 4.2 + f1 * 2.2) * 0.5 + 0.5, 0.0, 1.0), 5.0);

    // Flying hyperspace star-streaks rushing outward from the vanishing point
    float starAng = floor((angle + LW_PI) / LW_TAU * 72.0);
    float starAngLocal = fract((angle + LW_PI) / LW_TAU * 72.0) - 0.5;
    float starSeed = lw_hash11(starAng * 9.13 + u.seed * 7.0);
    float starZ = fract(z * 0.28 - t * (0.55 + starSeed * 0.75) + starSeed * 5.0);
    float starStreak = smoothstep(0.14, 0.0, abs(starAngLocal)) * smoothstep(0.0, 0.15, starZ) * smoothstep(0.55, 0.15, starZ);

    float3 col = u.colorC.rgb * 0.16;
    col += u.colorA.rgb * (f2 * 0.85 + streaks * 0.95) * smoothstep(0.02, 0.45, r);
    col += u.colorB.rgb * (f1 * 0.75 + rings * 0.88) * smoothstep(0.02, 0.55, r);
    col += mix(u.colorA.rgb, float3(1.35, 1.40, 1.50), 0.55) * starStreak * smoothstep(0.05, 0.35, r) * 1.25;

    // Bright quantum singularity vanishing-point bloom
    float centerGlow = exp(-r * 6.5);
    col += mix(u.colorA.rgb, float3(1.4, 1.38, 1.5), 0.65) * centerGlow * 1.15;

    return lw_finalize(col, uv, u, 0.20);
}

// ============================================================================
// EXTRA 5: SACRED GEOMETRY KALEIDOSCOPE MANDALA
// ============================================================================
fragment float4 wallpaper_kaleidoscope_dream(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0) * 1.35;
    float2 m = (u.mouse - 0.5) * 0.15;
    float t = u.time * 0.32;

    float2 cp = p - m * 0.25;
    // Kaleidoscope N-fold radial symmetry
    float folds = floor(6.0 + u.params.x * 6.0);
    float seg = LW_TAU / folds;

    float3 col = u.colorC.rgb * 0.14;
    float2 z = cp;

    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        float a = atan2(z.y, z.x) + t * (0.18 * (i % 2 == 0 ? 1.0 : -1.0));
        float r = length(z);
        a = abs(lw_mod(a, seg) - seg * 0.5);
        z = float2(cos(a), sin(a)) * r;

        z = abs(z) - float2(0.24 + 0.06 * sin(t + fi), 0.18 + 0.05 * cos(t * 0.8 + fi));
        z = lw_rot(0.45 + u.params.y * 0.5 + sin(t * 0.35 + fi) * 0.18) * z;
        z *= 1.32;

        float d1 = abs(length(z) - 0.34);
        float d2 = min(abs(z.x), abs(z.y));
        float ring = exp(-d1 * 18.0);
        float filigree = exp(-d2 * 24.0) * exp(-length(z) * 1.8);

        float3 layerCol = mix(u.colorA.rgb, u.colorB.rgb, fi / 3.0);
        if (i == 3) {
            layerCol = mix(layerCol, float3(1.3, 1.12, 0.72), 0.45);
        }
        col += layerCol * (ring * 0.62 + filigree * 0.45) / (1.0 + fi * 0.22);
    }

    // Center lotus bloom
    float centerR = length(cp);
    col += mix(u.colorA.rgb, float3(1.35, 1.25, 1.05), 0.45) * exp(-centerR * 5.2) * 0.42;

    return lw_finalize(col, uv, u, 0.18);
}

"""#
}

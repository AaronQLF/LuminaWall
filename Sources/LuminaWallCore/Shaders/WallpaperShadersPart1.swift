import Foundation

enum WallpaperShadersPart1 {
    static let source: String = #"""

// ============================================================================
// 1. LIQUID SILK (Interactive liquid satin swirl + cursor specular spotlight)
// ============================================================================
static inline float lw_silk_field(float2 p, float t, float seed, thread float2& qOut, thread float2& rOut) {
    float2 q = float2(
        lw_fbm(p + float2(seed, 0.0) + t * float2(0.12, -0.08), 4),
        lw_fbm(p + float2(5.2 + seed, 1.3) + t * float2(-0.09, 0.11), 4)
    );
    float2 r = float2(
        lw_fbm(p + 3.4 * q + float2(1.7, 9.2) + t * float2(0.14, 0.06), 4),
        lw_fbm(p + 3.4 * q + float2(8.3, 2.8) + t * float2(-0.11, -0.09), 4)
    );
    qOut = q;
    rOut = r;
    return lw_fbm(p + 2.8 * r + t * 0.05, 4);
}

fragment float4 wallpaper_liquid_silk(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 rawP = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float2 vel = u.mousePhysics.xy;

    // Tactile fluid swirl & ripple wake following the cursor
    float2 mouseWarp = lw_vortex_warp(rawP, mp, vel, energy, react, 0.34, 1.35);
    float2 dirM = rawP - mp;
    float distM = length(dirM);
    float ripple = sin(distM * 26.0 - u.time * 5.0) * exp(-distM * 4.8) * (0.045 + 0.08 * energy) * react;
    float2 p = (rawP + mouseWarp + (dirM / max(distM, 0.001)) * ripple) * (1.25 + u.params.x * 0.5);
    float t = u.time * 0.24;

    p = lw_rot(sin(t * 0.25) * 0.15 + u.params.y * 0.8) * p;

    float2 q, r;
    float f = lw_silk_field(p, t, u.seed, q, r);

    float eps = 0.012;
    float2 qx, rx, qy, ry;
    float fx = lw_silk_field(p + float2(eps, 0.0), t, u.seed, qx, rx);
    float fy = lw_silk_field(p + float2(0.0, eps), t, u.seed, qy, ry);
    float3 normal = normalize(float3((f - fx) * 18.0, (f - fy) * 18.0, 1.0));

    // Primary studio light dynamically tracks the cursor position!
    float3 lightDir1 = normalize(float3(mix(0.65, mp.x * 1.6, clamp(react * 0.75, 0.0, 1.0)),
                                        mix(0.55, mp.y * 1.6, clamp(react * 0.75, 0.0, 1.0)),
                                        0.72));
    float3 lightDir2 = normalize(float3(-0.72, -0.35, 0.65));
    float3 viewDir = float3(0.0, 0.0, 1.0);

    float diff1 = max(dot(normal, lightDir1), 0.0);
    float diff2 = max(dot(normal, lightDir2), 0.0);
    float spec1 = pow(max(dot(reflect(-lightDir1, normal), viewDir), 0.0), 18.0);
    float spec2 = pow(max(dot(reflect(-lightDir2, normal), viewDir), 0.0), 12.0);
    float fresnel = pow(1.0 - max(dot(normal, viewDir), 0.0), 3.0);

    float3 deepBase = u.colorC.rgb * 0.24;
    float3 midShade = u.colorC.rgb * 0.75 + u.colorB.rgb * 0.25;
    float3 ribA = u.colorA.rgb * 1.05;
    float3 ribB = u.colorB.rgb * 1.05;
    float3 pearl = mix(ribA, float3(1.15, 0.96, 0.84), 0.55);

    float3 base = mix(deepBase, midShade, smoothstep(0.22, 0.68, f));
    base = mix(base, ribA, smoothstep(0.38, 0.88, length(q) * 0.88) * 0.85);
    base = mix(base, ribB, smoothstep(0.46, 0.94, r.x * 1.12) * 0.88);
    base = mix(base, pearl, smoothstep(0.66, 0.96, f * r.y * 1.65) * 0.68);

    float foldShade = smoothstep(0.18, 0.82, f);
    float3 col = base * (0.28 + 0.72 * diff1 + 0.25 * diff2) * (0.55 + 0.65 * foldShade);
    col += mix(ribA, float3(1.15, 1.18, 1.25), 0.45) * spec1 * (0.68 + 0.35 * react);
    col += mix(ribB, float3(1.15, 0.92, 1.05), 0.35) * spec2 * 0.45;
    col += mix(ribA, ribB, f) * fresnel * 0.48;

    // Soft silk sheen glow right under the cursor
    float cursorSheen = exp(-distM * 4.5) * react * (0.22 + 0.35 * energy);
    col += mix(ribA, pearl, 0.55) * cursorSheen;

    return lw_finalize(col, uv, u, 0.14);
}

// ============================================================================
// 2. DEEP COSMOS NEBULA (Interactive starlight gravity lens & deep parallax)
// ============================================================================
static inline float3 lw_star_layer(float2 uv, float scale, float time, float seed) {
    float2 gv = fract(uv * scale) - 0.5;
    float2 id = floor(uv * scale);
    float3 acc = float3(0.0);

    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 offs = float2(float(x), float(y));
            float2 cell = id + offs;
            float n = lw_hash21(cell + seed * 37.3);
            if (n < 0.72) continue;

            float2 rnd = lw_hash22(cell * 1.37 + seed * 11.7) - 0.5;
            float2 d = gv - offs - rnd * 0.75;
            float dist = length(d);

            float size = pow((n - 0.72) / 0.28, 2.4) * 0.085 + 0.008;
            float twinkle = 0.72 + 0.28 * sin(time * (1.2 + n * 4.5) + n * 62.0);
            float core = size / (dist * dist * 45.0 + 0.004);
            float rays = 0.0;
            if (n > 0.94) {
                float rx = max(0.0, 1.0 - abs(d.x * d.y * 320.0)) * exp(-dist * 10.0);
                rays = rx * 0.42;
            }

            float3 starCol = mix(float3(0.68, 0.82, 1.0), float3(1.0, 0.86, 0.70), lw_hash21(cell + 19.1));
            acc += starCol * (core * 0.06 + rays) * twinkle * smoothstep(0.55, 0.05, dist);
        }
    }
    return acc;
}

fragment float4 wallpaper_cosmos_nebula(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float2 vel = u.mousePhysics.xy;
    float2 m = mp * 0.28 * react;
    float t = u.time * 0.065;

    float3 col = float3(0.008, 0.010, 0.025);

    // Cursor acts as a gentle gravitational distortion parting cosmic gas clouds
    float2 dM = p - mp;
    float distM = length(dM);
    float2 gravPull = -dM * exp(-distM * 4.2) * 0.28 * react + lw_vortex_warp(p, mp, vel, energy, react, 0.36, 0.85);

    float2 np = (p + gravPull) * 1.45 + m * 0.55 + float2(u.seed * 0.7, u.seed * 0.4);
    float2 warp1 = float2(
        lw_fbm(np + float2(t * 0.6, -t * 0.4), 5),
        lw_fbm(np + float2(4.2 - t * 0.5, 2.7 + t * 0.3), 5)
    );
    float cloudA = lw_fbm(np * 1.2 + warp1 * 1.85 + float2(t * 0.25, 0.0), 5);
    float cloudB = lw_fbm(np * 2.1 - warp1 * 1.45 + float2(-t * 0.2, t * 0.3), 5);
    float filaments = lw_ridged_fbm(np * 1.85 + warp1 * 1.5, 4);
    float dust = smoothstep(0.42, 0.76, lw_fbm(np * 1.55 + float2(9.1, 3.4) + warp1 * 0.9, 4));

    float3 nebA = u.colorA.rgb * 1.05;
    float3 nebB = u.colorB.rgb * 1.05;
    float3 nebC = u.colorC.rgb * 1.15;
    float3 nebGold = mix(nebA, float3(1.15, 0.85, 0.48), 0.55);

    float3 neb = float3(0.0);
    neb += nebA * pow(smoothstep(0.28, 0.85, cloudA), 1.5) * 0.95;
    neb += nebB * pow(smoothstep(0.32, 0.86, cloudB), 1.6) * 0.85;
    neb += nebC * pow(smoothstep(0.44, 0.92, cloudA * cloudB * 1.85), 1.4) * 1.05;
    neb += nebGold * pow(smoothstep(0.55, 0.95, filaments * cloudA * 1.4), 2.0) * 1.05;

    // Bright starlight beacon illuminating the nebula wherever the cursor glides
    float cursorLight = exp(-distM * 3.8) * react * (0.48 + 0.45 * energy);
    neb += mix(nebA, float3(1.15, 0.98, 1.25), 0.5) * cursorLight;

    col += neb * (1.0 - dust * 0.58);

    // Responsive 3-depth parallax starfields bending subtly around the cursor
    float2 starLens = dM * exp(-distM * 5.0) * 0.14 * react;
    col += lw_star_layer(p + starLens + float2(t * 0.04, t * 0.015) + m * 0.20, 6.5, u.time, 1.0 + u.seed) * 0.55;
    col += lw_star_layer(p + starLens * 1.4 + float2(t * 0.09, t * 0.035) + m * 0.48, 4.2, u.time, 2.0 + u.seed) * 0.85;
    col += lw_star_layer(p + starLens * 1.9 + float2(t * 0.16, t * 0.06) + m * 0.85, 2.6, u.time, 3.0 + u.seed) * 1.15;

    return lw_finalize(col, uv, u, 0.18);
}

// ============================================================================
// 3. CYBERPUNK / LO-FI RAIN ON GLASS (Interactive glass wipe + droplet push)
// ============================================================================
static inline float3 lw_rain_layer(float2 uv, float t, float scale) {
    float2 aspect = float2(2.2, 1.0);
    float2 st = uv * scale * aspect;
    st.y += t * 0.26;

    float2 id = floor(st);
    float n = lw_hash21(id);
    st.y += n * 6.3;
    id = floor(st);

    float2 gv = fract(st) - 0.5;
    float rn = lw_hash21(id * 1.73 + 13.1);
    float timePhase = t * (0.85 + rn * 0.55) + rn * LW_TAU;

    float xOff = (rn - 0.5) * 0.48 + sin(uv.y * 16.0 + rn * 20.0) * 0.08 * sin(uv.y * 4.5 + rn * 8.0);
    float yOff = -sin(timePhase + sin(timePhase + sin(timePhase) * 0.5)) * 0.42;
    float2 dropPos = (gv - float2(xOff, yOff)) / aspect;
    float2 tearPos = dropPos * float2(1.0, 0.82);
    float drop = smoothstep(0.088, 0.025, length(tearPos));

    float2 trailPos = (gv - float2(xOff, t * 0.26)) / aspect;
    trailPos.y = (fract(trailPos.y * 7.0) - 0.5) / 7.0;
    float trailMask = smoothstep(-0.02, 0.04, gv.y - yOff) * smoothstep(0.48, yOff, gv.y);
    float trail = smoothstep(0.036, 0.008, length(trailPos)) * trailMask;
    float streak = smoothstep(0.052, 0.015, abs(dropPos.x)) * trailMask * 0.55;

    float2 offset = dropPos * drop * 38.0 + trailPos * trail * 24.0;
    float mask = clamp(drop + trail * 0.85 + streak * 0.45, 0.0, 1.0);
    return float3(offset, mask);
}

static inline float3 lw_neon_city_bg(float2 uv, float aspect, float t, constant ShaderUniforms& u) {
    float2 p = (uv - 0.5) * float2(aspect, 1.0);
    float3 bg = mix(u.colorC.rgb * 0.14 + float3(0.018, 0.015, 0.045), u.colorA.rgb * 0.12 + float3(0.012, 0.032, 0.070), smoothstep(-0.5, 0.5, p.y));
    bg += u.colorB.rgb * 0.16 * exp(-abs(p.y + 0.04) * 3.6);

    for (int i = 0; i < 20; i++) {
        float fi = float(i);
        float rx = lw_hash11(fi * 3.17 + 1.3 + u.seed) * 1.9 - 0.95;
        float ry = lw_hash11(fi * 7.91 + 2.7 + u.seed) * 0.85 - 0.36;
        float radius = 0.055 + lw_hash11(fi * 5.31 + u.seed) * 0.11;
        float pulse = 0.72 + 0.28 * sin(t * (0.9 + lw_hash11(fi * 2.1) * 1.8) + fi * 2.1);

        float2 pos = float2(rx * aspect * 0.62 + sin(t * 0.15 + fi) * 0.04, ry);
        float d = length(p - pos);
        float bokeh = smoothstep(radius, radius * 0.55, d) * (0.65 + 0.35 * smoothstep(radius * 0.45, radius * 0.92, d));
        float halo = exp(-d * (4.5 / max(radius, 0.05))) * 0.26;

        float palettePick = lw_hash11(fi * 11.3 + u.seed);
        float3 lightCol;
        if (palettePick < 0.38) {
            lightCol = u.colorA.rgb * 1.25;
        } else if (palettePick < 0.74) {
            lightCol = u.colorB.rgb * 1.25;
        } else {
            lightCol = mix(u.colorC.rgb, float3(1.2, 0.85, 0.45), 0.55) * 1.2;
        }

        bg += lightCol * (bokeh * 0.42 + halo) * pulse;
    }

    float colBands = sin(p.x * 16.0) * 0.5 + 0.5;
    bg += u.colorA.rgb * 0.12 * colBands * smoothstep(0.35, -0.45, p.y) * 0.55;
    return bg;
}

fragment float4 wallpaper_cyberpunk_rain(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 p = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;
    float2 m = mp * 0.11 * react;
    float t = u.time * 0.75;

    // Warm finger-wipe clearing condensation & pushing nearby droplets outward!
    float distM = length(p - mp);
    float wipeRadius = 0.16 + 0.08 * energy;
    float wipeClear = smoothstep(wipeRadius, wipeRadius * 0.32, distM) * clamp(react, 0.0, 1.0);
    float wipeRim = exp(-abs(distM - wipeRadius * 0.75) * 32.0) * react;

    float2 pushUV = (p - mp) * exp(-distM * 7.5) * 0.045 * react;
    float2 rainUV = uv - pushUV;

    float3 r1 = lw_rain_layer(rainUV + m * 0.25 + float2(u.seed * 0.1, 0.0), t * 0.95, 5.2);
    float3 r2 = lw_rain_layer(rainUV * 1.18 + float2(0.37, 0.19) + m * 0.18, t * 1.25, 8.8);

    float2 dropOffset = (r1.xy * 0.055 + r2.xy * 0.032) * (1.0 - wipeClear * 0.85);
    float dropMask = clamp(r1.z + r2.z * 0.75, 0.0, 1.0) * (1.0 - wipeClear * 0.82);

    float2 mistCoord = rainUV * float2(u.aspect, 1.0) * 28.0;
    float2 mistGrid = fract(mistCoord) - 0.5;
    float2 mistId = floor(mistCoord);
    float mistRnd = lw_hash21(mistId + u.seed * 3.0);
    float2 mistDelta = mistGrid - (lw_hash22(mistId + 3.0) - 0.5) * 0.42;
    float mistDrop = smoothstep(0.32, 0.08, length(mistDelta)) * step(0.50, mistRnd) * (1.0 - wipeClear);
    dropOffset += mistDelta * mistDrop * 0.018;
    dropMask = clamp(dropMask + mistDrop * 0.45, 0.0, 1.0);

    // Subtle glass refraction bump around wiped circle rim
    dropOffset += ((p - mp) / max(distM, 0.001)) * wipeRim * 0.015;

    float2 sampleUV = uv - dropOffset;
    float3 crisp = lw_neon_city_bg(sampleUV + m, u.aspect, t, u);

    float clarity = clamp(max(dropMask, wipeClear), 0.0, 1.0);
    float blurR = mix(0.026, 0.001, clarity);
    float3 blurred = (
        lw_neon_city_bg(sampleUV + m + float2( blurR,  blurR * 0.6), u.aspect, t, u) +
        lw_neon_city_bg(sampleUV + m + float2(-blurR,  blurR * 0.6), u.aspect, t, u) +
        lw_neon_city_bg(sampleUV + m + float2( blurR, -blurR * 0.6), u.aspect, t, u) +
        lw_neon_city_bg(sampleUV + m + float2(-blurR, -blurR * 0.6), u.aspect, t, u)
    ) * 0.25;

    float3 col = mix(blurred * 0.82 + float3(0.015, 0.020, 0.034), crisp * 1.28, clarity);

    float3 dropNormal = normalize(float3(dropOffset * 55.0, 1.0));
    float spec = pow(clamp(dot(dropNormal, normalize(float3(-0.35, 0.72, 0.58))), 0.0, 1.0), 10.0);
    float rim = clamp(length(dropOffset) * 32.0, 0.0, 1.0);
    col += float3(0.72, 0.92, 1.15) * (spec * 0.65 + rim * 0.22) * dropMask;
    col += mix(u.colorA.rgb, float3(0.95, 0.98, 1.1), 0.5) * wipeRim * (0.28 + 0.25 * energy);

    return lw_finalize(col, uv, u, 0.20);
}

// ============================================================================
// 4. SOLAR CORONA ECLIPSE (Cursor-tracked diamond ring & magnetic flares)
// ============================================================================
fragment float4 wallpaper_solar_corona(VertexOut in [[stage_in]], constant ShaderUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float2 rawP = (uv - 0.5) * float2(u.aspect, 1.0);
    float2 mp = lw_mouse_p(u);
    float react = u.mousePhysics.w;
    float energy = u.mousePhysics.z;

    // Gentle gravitational parallax shift of the eclipse
    float2 p = rawP - mp * 0.16 * react;
    float t = u.time * 0.35;

    float r = length(p);
    float angle = lw_safe_atan2(p.y, p.x);

    float3 col = float3(0.008, 0.007, 0.012);
    float2 sc = floor(p * 60.0);
    float2 sl = fract(p * 60.0) - 0.5;
    float sr = lw_hash21(sc + u.seed);
    if (sr > 0.968 && r > 0.34) {
        float star = smoothstep(0.10, 0.0, length(sl - (lw_hash22(sc + 2.0) - 0.5) * 0.5));
        col += float3(0.85, 0.88, 1.0) * star * 0.45 * smoothstep(0.34, 0.52, r);
    }

    float sunRadius = 0.255;
    float2 polarA = float2(cos(angle) * 2.2, sin(angle) * 2.2) + float2(t * 0.22 + u.seed, -t * 0.16);
    float2 polarB = float2(cos(angle * 2.0 + t * 0.15) * 1.8, sin(angle * 2.0 - t * 0.12) * 1.8);
    float plasma1 = lw_fbm(polarA * (1.2 + r * 2.8) - float2(r * 3.8 - t * 0.65, 0.0), 5);
    float plasma2 = lw_ridged_fbm(polarB * (1.4 + r * 2.2) - float2(r * 2.6 - t * 0.45, t * 0.2), 4);
    float plasma = plasma1 * 0.62 + plasma2 * 0.58;

    // Magnetic solar prominence stretches outward toward the cursor direction!
    float baseFlareAngle = 0.78 + u.params.x * 2.5 + sin(t * 0.28) * 0.25;
    float mouseDistFromCenter = length(mp);
    float mouseAngle = (mouseDistFromCenter > 0.001) ? lw_safe_atan2(mp.y, mp.x) : baseFlareAngle;
    float angleDiff = lw_safe_atan2(sin(angle - mouseAngle), cos(angle - mouseAngle));
    float magneticPull = exp(-abs(angleDiff) * 3.2) * react * smoothstep(0.0, 0.08, mouseDistFromCenter) * (0.65 + 0.85 * energy);

    float plume = 0.72 + 0.38 * sin(angle * 3.0 + t * 0.3 + u.seed) * cos(angle * 2.0 - t * 0.22) + magneticPull * 0.75;
    float radialDist = max(r - sunRadius, 0.0);

    float innerRim = exp(-abs(r - sunRadius) * 44.0) * (0.95 + 0.45 * plasma + magneticPull * 0.55);
    float corona = exp(-radialDist * (4.6 - plasma * 1.8 - magneticPull * 1.1)) * (0.35 + 1.25 * plasma) * plume;
    float outerHalo = exp(-radialDist * 2.1) * 0.22;

    // Diamond-ring flare tracks the cursor angle seamlessly around the eclipsed sun!
    float flareAngle = mix(baseFlareAngle, mouseAngle, clamp(react * smoothstep(0.0, 0.06, mouseDistFromCenter) * 0.85, 0.0, 1.0));
    float2 flarePos = float2(cos(flareAngle), sin(flareAngle)) * sunRadius;
    float flareDist = length(p - flarePos);
    float diamond = (exp(-flareDist * 16.0) * 1.55 + exp(-flareDist * 5.0) * 0.42) * (1.0 + 0.55 * energy * react);

    float3 outerCol = u.colorB.rgb * 1.15;
    float3 midCol   = u.colorA.rgb * 1.25;
    float3 whiteHot = mix(midCol, float3(1.48, 1.40, 1.25), 0.62);

    float3 fireCol = mix(outerCol, midCol, smoothstep(0.0, 0.65, corona));
    fireCol = mix(fireCol, whiteHot, smoothstep(0.45, 1.15, corona + innerRim * 0.6));

    col += fireCol * corona * 1.15;
    col += whiteHot * innerRim * 1.22;
    col += outerCol * outerHalo;
    col += whiteHot * diamond * 0.82;

    float moonMask = smoothstep(sunRadius - 0.004, sunRadius + 0.004, r);
    float moonTex = lw_fbm(p * 11.0 + float2(3.2, 1.8), 4);
    float3 darkMoon = float3(0.010, 0.011, 0.016) + outerCol * 0.025 * moonTex;
    col = mix(darkMoon, col, moonMask);

    return lw_finalize(col, uv, u, 0.16);
}

"""#
}

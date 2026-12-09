import Foundation

enum ShaderCommon {
    static let source: String = #"""
#include <metal_stdlib>
using namespace metal;

struct ShaderUniforms {
    float time;
    float brightness;
    float saturation;
    float aspect;
    float2 resolution;
    float2 mouse;
    float speed;
    float seed;
    float variant;
    float intensity;
    float4 colorA;
    float4 colorB;
    float4 colorC;
    float4 params;
    float4 mousePhysics;
};

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

vertex VertexOut fullscreen_vertex(uint vid [[vertex_id]]) {
    // Fullscreen oversized triangle (zero vertex buffer overhead).
    float2 positions[3] = {
        float2(-1.0, -1.0),
        float2( 3.0, -1.0),
        float2(-1.0,  3.0)
    };
    VertexOut out;
    out.position = float4(positions[vid], 0.0, 1.0);
    // Flip Y so uv.y = 0 is bottom, uv.y = 1 is top (natural shader coordinates).
    out.uv = positions[vid] * 0.5 + 0.5;
    return out;
}

// MARK: - Math & Noise Utilities

constant float LW_PI = 3.14159265359;
constant float LW_TAU = 6.28318530718;

static inline float lw_mod(float x, float y) {
    return x - y * floor(x / y);
}

static inline float lw_safe_atan2(float y, float x) {
    return (abs(x) + abs(y) > 1e-5) ? atan2(y, x) : 0.0;
}

static inline float2 lw_mod2(float2 x, float2 y) {
    return x - y * floor(x / y);
}

static inline float2x2 lw_rot(float a) {
    float c = cos(a);
    float s = sin(a);
    return float2x2(float2(c, s), float2(-s, c));
}

static inline float lw_hash11(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

static inline float lw_hash21(float2 p) {
    float3 p3 = fract(float3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

static inline float2 lw_hash22(float2 p) {
    float3 p3 = fract(float3(p.xyx) * float3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.xx + p3.yz) * p3.zy);
}

static inline float lw_noise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    float a = lw_hash21(i);
    float b = lw_hash21(i + float2(1.0, 0.0));
    float c = lw_hash21(i + float2(0.0, 1.0));
    float d = lw_hash21(i + float2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

static inline float lw_fbm(float2 p, int octaves) {
    float value = 0.0;
    float amp = 0.5;
    float2x2 m = float2x2(float2(0.80, 0.60), float2(-0.60, 0.80));
    for (int i = 0; i < octaves; i++) {
        value += amp * lw_noise(p);
        p = m * p * 2.02 + float2(17.1, 31.7);
        amp *= 0.5;
    }
    return value;
}

static inline float lw_ridged_fbm(float2 p, int octaves) {
    float value = 0.0;
    float amp = 0.5;
    float2x2 m = float2x2(float2(0.80, 0.60), float2(-0.60, 0.80));
    for (int i = 0; i < octaves; i++) {
        float n = 1.0 - abs(lw_noise(p) * 2.0 - 1.0);
        value += amp * n * n;
        p = m * p * 2.05 + float2(9.2, 23.4);
        amp *= 0.5;
    }
    return value;
}

static inline float3 lw_palette(float t, float3 a, float3 b, float3 c, float3 d) {
    return a + b * cos(LW_TAU * (c * t + d));
}

static inline float2 lw_mouse_p(constant ShaderUniforms& u) {
    return (u.mouse - 0.5) * float2(u.aspect, 1.0);
}

static inline float2 lw_vortex_warp(
    float2 p,
    float2 mp,
    float2 vel,
    float energy,
    float react,
    float radius,
    float strength
) {
    if (react <= 0.001) return float2(0.0);
    float2 d = p - mp;
    float dist = length(d);
    float falloff = exp(-(dist * dist) / max(radius * radius, 0.001));
    // Smooth tangential swirl + directional wake drag in direction of cursor movement
    float swirlAngle = falloff * react * strength * (0.45 + energy * 1.15);
    float2 swirled = (lw_rot(swirlAngle) * d) - d;
    float2 drag = -vel * falloff * react * (0.09 * strength);
    return swirled + drag;
}

static inline float3 lw_aces_tonemap(float3 x) {
    const float a = 2.51;
    const float b = 0.03;
    const float c = 2.43;
    const float d = 0.59;
    const float e = 0.14;
    return clamp((x * (a * x + b)) / (x * (c * x + d) + e), 0.0, 1.0);
}

static inline float4 lw_finalize(float3 col, float2 uv, constant ShaderUniforms& u, float vignetteStrength) {
    col = max(col, float3(0.0));
    col = lw_aces_tonemap(col);

    // Saturation control
    float luma = dot(col, float3(0.2126, 0.7152, 0.0722));
    col = mix(float3(luma), col, u.saturation);

    // Brightness control
    col *= u.brightness;

    // Subtle cinematic vignette
    float2 v = uv * 2.0 - 1.0;
    float vig = 1.0 - dot(v, v) * vignetteStrength;
    col *= clamp(vig, 0.35, 1.0);

    // 8-bit micro-dither eliminates banding on Retina displays
    float dither = (lw_hash21(uv * u.resolution + fract(u.time)) - 0.5) / 255.0;
    col = clamp(col + dither, 0.0, 1.0);

    return float4(col, 1.0);
}

"""#
}

#version 460 core
#include <flutter/runtime_effect.glsl>

// ---------------------------------------------------------------------------
// Horizon - 3D star fragment shader.
//
// Renders a lit sphere with an animated plasma surface, atmospheric limb
// brightening and a soft radiant corona. The star only becomes solid as
// `uCore` rises; the corona blooms in as `uBloom` approaches 1.
// ---------------------------------------------------------------------------

precision highp float;

uniform vec2  uCenter;       // star centre in px
uniform float uRadius;       // star body radius in px
uniform float uTime;         // seconds
uniform float uCore;         // 0..1 how "solid" the star is
uniform float uHalo;         // 0..1 general glow strength
uniform float uBloom;        // 0..1 full-energy corona strength
uniform float uPulse;        // first-light flash 0..1
uniform float uYaw;          // camera rotation around the vertical axis (rad)
uniform float uPitch;        // camera rotation around the horizontal axis (rad)
uniform vec3  uColor;        // per-goal accent tint (0..1 RGB)
uniform float uComeback;     // 0..1 warm lift when the star wakes after absence
uniform float uMilestone;    // 0..1 celebratory corona swell
uniform float uRecede;       // 0..1 settling motion as the star is let to rest
uniform float uDormant;      // 0..1 persistent dormancy: dimmer, farther
uniform float uGather;       // 0..1 hold-to-visit: core warms as dust draws in

out vec4 fragColor;

// --- hash / value noise -----------------------------------------------------
vec3 hash33(vec3 p) {
    p = vec3(dot(p, vec3(127.1, 311.7, 74.7)),
             dot(p, vec3(269.5, 183.3, 246.1)),
             dot(p, vec3(113.5, 271.9, 124.6)));
    return fract(sin(p) * 43758.5453123) * 2.0 - 1.0;
}

float noise(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);

    float n = mix(
        mix(mix(dot(hash33(i + vec3(0,0,0)), f - vec3(0,0,0)),
                dot(hash33(i + vec3(1,0,0)), f - vec3(1,0,0)), u.x),
            mix(dot(hash33(i + vec3(0,1,0)), f - vec3(0,1,0)),
                dot(hash33(i + vec3(1,1,0)), f - vec3(1,1,0)), u.x), u.y),
        mix(mix(dot(hash33(i + vec3(0,0,1)), f - vec3(0,0,1)),
                dot(hash33(i + vec3(1,0,1)), f - vec3(1,0,1)), u.x),
            mix(dot(hash33(i + vec3(0,1,1)), f - vec3(0,1,1)),
                dot(hash33(i + vec3(1,1,1)), f - vec3(1,1,1)), u.x), u.y),
        u.z);
    return n;
}

// fractal brownian motion - layered noise for plasma detail
float fbm(vec3 p) {
    float v = 0.0;
    float amp = 0.5;
    for (int i = 0; i < 5; i++) {
        v += amp * noise(p);
        p *= 2.02;
        amp *= 0.5;
    }
    return v;
}

// Rotate a vector by yaw (around Y) then pitch (around X). Used to spin the
// star's surface/lighting so the whole ball turns in 3D.
vec3 rotateYawPitch(vec3 v, float yaw, float pitch) {
    float cy = cos(yaw),   sy = sin(yaw);
    float cx = cos(pitch), sx = sin(pitch);
    // Yaw about Y.
    v = vec3(cy * v.x + sy * v.z, v.y, -sy * v.x + cy * v.z);
    // Pitch about X.
    v = vec3(v.x, cx * v.y - sx * v.z, sx * v.y + cx * v.z);
    return v;
}

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;
    vec2 d = fragCoord - uCenter;
    float dist = length(d);
    float r = uRadius;

    vec3 col = vec3(0.0);
    float alpha = 0.0;

    // Dormancy dims the whole star (light still present, just distant). The
    // milestone flare temporarily lifts brightness. Combine into one factor
    // applied to the emissive layers below. Never reaches 0 — the star endures.
    float dim = mix(1.0, 0.46, clamp(uDormant, 0.0, 1.0));
    // The receding motion adds a brief extra settle on top of steady dormancy,
    // so the moment of being let to rest reads as a soft dip, not an instant cut.
    dim *= mix(1.0, 0.8, clamp(uRecede, 0.0, 1.0));
    dim *= 1.0 + uMilestone * 0.35;
    // Warmth from waking (comeback) and from an active hold-to-visit gather.
    float warm = clamp(uComeback * 0.6 + uGather * 0.5, 0.0, 1.0);

    // Light comes mostly from the front and slightly below/right, matching the
    // reference where the lower half glows brightest. Kept close to the view
    // direction so the sphere reads as a luminous ball, not a shadowed planet.
    vec3 lightDir = normalize(vec3(0.18, 0.42, 0.9));

    // --- 3D halo warp -------------------------------------------------------
    // A flat radial glow (dist from centre) reads as a 2D sticker. The star now
    // tumbles around the horizontal (X) axis, so to make the corona feel like an
    // atmosphere wrapped around that *rolling sphere* we:
    //  1. slide its centre vertically with the pitch (and a touch of yaw), so the
    //     brightest point drifts up/down as the star rolls, and
    //  2. foreshorten it into an ellipse whose vertical squash tracks pitch,
    //     the way a ring around a tilted sphere projects to an oval.
    // `hd` replaces `dist` in the halo/corona layers below.
    float haloLift  = sin(uPitch) * r * 0.22;        // vertical drift (X-axis roll)
    float haloShift = sin(uYaw) * r * 0.12;          // slight horizontal drift
    vec2  hOff = d - vec2(haloShift, haloLift);
    // Vertical foreshortening: widest when facing us, squashed at 3/4 view.
    float squash = 0.78 + 0.22 * abs(cos(uPitch));
    vec2  hE = vec2(hOff.x, hOff.y / squash);
    float hd = length(hE);

    // --- radiant corona (blooms at full energy) ----------------------------
    // Built from several concentric layers, each with its own reach, colour,
    // brightness and falloff. They breathe out of phase so the aura shimmers
    // instead of pulsing as one solid ring.
    // The milestone flare briefly swells the corona even before full energy,
    // so a reached milestone reads as a small burst of light around the star.
    float bloom = clamp(uBloom + uMilestone * 0.5, 0.0, 1.4);
    if (bloom > 0.001) {
        // layer params: xy = colour mixed below, z = radius mult, w = strength
        // We inline five layers from inner (hot/white) to outer (deep blue).
        // Each: reachMult, falloff exponent, strength, breathe speed & phase.

        // Layer 1 - innermost, hot white-cyan, tight and bright.
        {
            float br = 0.94 + 0.06 * sin(uTime * 2.1);
            float cR = r * (1.62 + bloom * 0.56) * br;
            float g = pow(1.0 - clamp(hd / cR, 0.0, 1.0), 3.8);
            col += vec3(0.98, 1.0, 1.0) * g * bloom * 0.82;
            alpha = max(alpha, g * bloom * 0.95);
        }
        // Layer 2 - bright accent mid halo.
        {
            float br = 0.9 + 0.1 * sin(uTime * 1.5 + 1.0);
            float cR = r * (2.18 + bloom * 0.96) * br;
            float g = pow(1.0 - clamp(hd / cR, 0.0, 1.0), 2.85);
            col += mix(vec3(1.0), uColor, 0.72) * g * bloom * 0.68;
            alpha = max(alpha, g * bloom * 0.68);
        }
        // Layer 3 - accent band, wider and softer.
        {
            float br = 0.88 + 0.12 * sin(uTime * 1.1 + 2.3);
            float cR = r * (2.95 + bloom * 1.28) * br;
            float g = pow(1.0 - clamp(hd / cR, 0.0, 1.0), 2.3);
            col += uColor * 0.88 * g * bloom * 0.46;
            alpha = max(alpha, g * bloom * 0.46);
        }
        // Layer 4 - outermost deep-accent bloom that melts into the sky.
        {
            float br = 0.85 + 0.15 * sin(uTime * 0.8 + 4.0);
            float cR = r * (3.85 + bloom * 1.62) * br;
            float g = pow(1.0 - clamp(hd / cR, 0.0, 1.0), 1.95);
            col += uColor * 0.58 * g * bloom * 0.28;
            alpha = max(alpha, g * bloom * 0.28);
        }
    }

    // --- soft outer glow ---------------------------------------------------
    {
        float gR = r * (1.74 + uHalo * 0.32 + uPulse * 0.52);
        float g = 1.0 - clamp(hd / gR, 0.0, 1.0);
        g = pow(g, 2.9);
        vec3 glowCol = mix(uColor * 0.85, mix(vec3(1.0), uColor, 0.25), g);
        col += glowCol * g * uHalo * 0.6;
        alpha = max(alpha, g * uHalo * 0.6);
    }

    // --- the sphere body ---------------------------------------------------
    if (dist < r) {
        // Reconstruct a sphere surface normal from screen position, WITH a mild
        // perspective so the ball looks like a solid 3D object rather than a
        // flat orthographic disc. A small perspective strength foreshortens the
        // surface toward the rim, giving a rounder, more dimensional read.
        vec2 uv = d / r;                     // -1..1 across the disc
        float k = 0.35;                      // perspective strength (0 = ortho)
        float z = sqrt(max(0.0, 1.0 - dot(uv, uv)));
        // View-space normal, then a subtle perspective warp of the depth term.
        vec3 viewNormal = normalize(vec3(uv, mix(z, z * z, k)));
        vec3 normal = viewNormal;

        // Rotate the surface point into the star's own (world) space so the
        // plasma texture and lighting turn with the camera - this is what makes
        // the star actually spin in 3D when yaw/pitch change.
        vec3 worldN = rotateYawPitch(viewNormal, uYaw, uPitch);

        // Surface plasma. Sampled in the star's local space so it wraps over
        // the surface and rotates with it. Two scales:
        //  - `granules`: large mottled blobs (the lumpy overall pattern)
        //  - `detail`:   high-frequency speckle (the pitted/grainy texture)
        vec3 sp = worldN * 2.4;
        float t = uTime * 0.08;
        float granules = fbm(sp + vec3(t, t * 0.35, -t * 0.2));
        granules += 0.55 * fbm(sp * 2.3 - vec3(t * 0.5, t, t * 0.3));
        granules = granules * 0.5 + 0.5;             // -> 0..1

        float detail = fbm(sp * 6.5 + vec3(-t * 0.4, t * 0.7, t));
        detail = detail * 0.5 + 0.5;                 // -> 0..1

        // Combine: granules drive the big pattern, detail roughens it. Higher
        // contrast than before so the core reads as pitted plasma, not smooth.
        float plasma = mix(granules, granules * detail, 0.5);
        plasma = clamp((plasma - 0.5) * 1.7 + 0.5, 0.0, 1.0); // boost contrast

        // Almost-flat lighting: the star is self-luminous, so we only add a
        // gentle brightening toward the light instead of a dark shaded side.
        float diff = clamp(dot(normal, lightDir), 0.0, 1.0);
        float lit = mix(0.74, 0.96, diff);           // never drops into shadow

        // Colour palette sampled from the reference: bright pale-cyan core
        // grading to a slightly deeper cyan, never dark blue.
        vec3 coreCol = mix(vec3(0.68, 0.75, 0.84), uColor, 0.34);  // cooler, dimmer core
        vec3 midCol  = mix(vec3(0.8, 0.86, 0.93), uColor, 0.82);   // accent body
        vec3 edgeCol = uColor * 0.74;                             // deeper accent edge

        // Radial fill: brightest at centre, easing to cyan partway out. This is
        // the diffuse "glowing ball" look; the limb ring is added separately.
        float rr = clamp(dist / r, 0.0, 1.0);
        vec3 body = mix(coreCol, midCol, smoothstep(0.0, 0.72, rr));
        body = mix(body, edgeCol, smoothstep(0.72, 0.95, rr));
        // Keep the very centre from blowing out so the plasma texture stays readable.
        body *= mix(0.74, 1.0, smoothstep(0.0, 0.22, rr));

        // Apply the soft lighting.
        body *= lit;
        // Plasma modulates brightness strongly: bright granules, dark pits.
        body *= 0.42 + 0.54 * plasma;

        // Limb brightening - a hot near-white rim. Both WHERE it sits and HOW
        // bright it is are driven by noise sampled in the star's ROTATED world
        // space (worldN), so the whole ragged edge is anchored to the surface
        // and spins with it. Nothing here uses a fixed screen-space ring.
        // Sample slightly INSIDE the silhouette (a point pulled toward the
        // viewer along z). Near the exact limb worldN barely changes as the star
        // yaws, so the rim would look frozen; sampling this inset point makes it
        // respond strongly to rotation.
        vec3 rimSample = rotateYawPitch(normalize(vec3(uv, z + 0.6)), uYaw, uPitch);
        float rimN =
              0.60 * noise(rimSample * 3.0 + vec3(0.0, 0.0, t * 2.0))
            + 0.30 * noise(rimSample * 7.0 + vec3(0.0, 0.0, t * 1.3))
            + 0.18 * noise(rimSample * 15.0 + vec3(0.0, 0.0, t));
        rimN = rimN * 0.5 + 0.5;                      // -> ~0..1
        // Tie the rim into the surface plasma too.
        rimN = mix(rimN, granules, 0.35);

        // Per-surface rim intensity: some stretches of the limb flare bright,
        // others stay dim. This is what reads as a spinning, uneven edge.
        float rimSurface = smoothstep(0.35, 0.9, rimN);
        float rimMask = smoothstep(0.72, 1.0, rr) * rimSurface;
        vec3 rimCol = mix(vec3(0.72, 0.9, 1.0), vec3(0.98, 1.0, 1.0), rimMask);
        body += rimCol * rimMask * (0.16 + 0.24 * uHalo + 0.14 * uBloom);

        // First-light pulse briefly heats the entire surface toward white.
        body = mix(body, vec3(0.84, 0.9, 0.96), clamp(uPulse * 0.08, 0.0, 1.0));
        // A comeback / hold-to-visit gather warms the surface toward the accent
        // (not white) — the core glows a little hotter as the star wakes / is held.
        body = mix(body, mix(vec3(1.0), uColor, 0.4), clamp(warm * 0.16, 0.0, 1.0));

        // The body only fully appears as the core forms.
        body *= smoothstep(0.0, 1.0, uCore);

        col += body;
        alpha = max(alpha, smoothstep(0.02, 0.25, uCore));
    }

    // Dormancy dims the whole emission (milestone lifts it); the star stays lit.
    col *= dim;
    alpha = clamp(alpha, 0.0, 1.0);
    fragColor = vec4(col, alpha);
}

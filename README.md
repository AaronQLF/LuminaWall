# LuminaWall

A native, GPU-accelerated animated desktop wallpaper app for macOS built with **Swift 6**, **Metal**, **SwiftUI**, and **AppKit**.

LuminaWall renders silky-smooth, resolution-independent animated wallpapers strictly behind your desktop icons across all connected displays — with zero video compression artifacts, live mouse parallax, menu bar controls, smart battery & Low Power Mode pausing, and optional custom MP4/MOV video wallpaper support.

## Stock Animated Wallpapers (56 Built-in Metal Wallpapers across 13 GPU Shaders)

- **Space (13 wallpapers)**: *Gargantua Accretion Disk*, *Quantum Blue Singularity*, *Violet Void Horizon*, *Crimson Event Horizon*, *Orion Violet Nebula*, *Carina Gold Pillars*, *Lagoon Teal Cosmos*, *Solar Eclipse Gold*, *Blue Supergiant Corona*, *Blood Moon Eclipse*, and more.
- **Sci-Fi (13 wallpapers)**: *Synthwave Horizon*, *Outrun Miami Cyan*, *Cyber Grid Bloodmoon*, *Emerald Matrix*, *Cyber Cyan Code*, *Crimson Override*, *Hyperspace Star Warp*, *Cyber Neon Wormhole*, *Golden Tesseract Flow*, and more.
- **Atmosphere (13 wallpapers)**: *Neon Rain Midnight*, *Lo-Fi Warm Cafe Rain*, *Vaporwave Pink Drizzle*, *Midnight Supercell*, *Violet Plasma Tempest*, *Volcanic Embers*, *Blue Plasma Sparks*, *Golden Forge Sparks*, and more.
- **Abstract (12 wallpapers)**: *Liquid Silk Sapphire*, *Rose Gold Satin*, *Emerald Velvet Flow*, *Prism Fluted Spectrum*, *Nordic Ice Crystal*, *Celestial Gold Mandala*, *Neon Lotus Kaleidoscope*, and more.
- **Minimal (5 wallpapers)**: *Obsidian Chrome*, *Zen Kintsugi Indigo*, *Jade & Gold Marble*, *Obsidian Rose Quartz*, *Crimson Lacquer Ink*.

Plus **Custom Video Wallpapers**: import any `.mp4`, `.mov`, or `.m4v` file for hardware-accelerated seamless looping via `AVQueuePlayer` + `AVPlayerLooper`.

## Building & Running LuminaWall

### Build and launch the macOS `.app` bundle
```bash
./scripts/build_app.sh
open dist/LuminaWall.app
```
You can also drag `dist/LuminaWall.app` into `/Applications` to install it permanently.

Closing the Gallery window keeps your animated wallpaper running quietly in the **menu bar** (`✨` icon), where you can pause/resume, switch wallpapers, shuffle, or reopen the Gallery anytime.

### Run the automated Metal GPU & engine test suite
```bash
swift test --disable-xctest --enable-swift-testing
```
The test suite compiles all 12 Metal shaders on your Mac's GPU, verifies Swift/Metal uniform alignment, renders offscreen frames to verify rich non-blank visuals and frame-to-frame animation, and verifies settings persistence.

## LuminaWall Pro

| Feature | Free | LuminaWall Pro ($9.99 Lifetime / $2.99 mo) |
| --- | --- | --- |
| Built-in Metal Wallpapers | **14 curated daily drivers** (all 5 categories) | **All 56 wallpapers** (+42 Pro exclusives incl. Black Holes, Lightning Storms & Warp Tunnels) |
| Live Pro Preview | Try any Pro shader live in Gallery | Apply any Pro shader to Desktop instantly |
| Max Refresh Rate | 60 Hz | **120 / 144 / 240 Hz (Triple-Buffered)** |
| Render Quality | Eco / Balanced | **Native Retina (100%)** |
| Mouse-Reactive GPU Physics | Subtle 35% preview | **Full 200% interactive strength** |
| Multi-Monitor Support | Primary display | **All connected displays** |
| Custom Video Loops (MP4/MOV) | — | **Unlimited seamless loops** |

Includes a **7-day full-access free trial** in-app and offline `LUMINA-PRO-XXXX-YYYY` license key activation.

## Marketing Campaign Kit

See [`marketing/`](marketing/) for the full launch kit:
- [CAMPAIGN_STRATEGY.md](marketing/CAMPAIGN_STRATEGY.md) — Positioning, ICPs, 4-week launch plan, and freemium conversion funnel
- [SOCIAL_AND_LAUNCH_COPY.md](marketing/SOCIAL_AND_LAUNCH_COPY.md) — Product Hunt, X/Twitter thread, Reddit posts, viral TikTok/Shorts scripts, and creator outreach email
- [LANDING_PAGE.html](marketing/LANDING_PAGE.html) — Standalone interactive mouse-reactive marketing landing page

## Requirements

- macOS 14.0 (Sonoma) or newer
- Metal-compatible Mac (Apple Silicon or Intel)

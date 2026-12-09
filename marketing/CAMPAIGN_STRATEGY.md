# LuminaWall — Go-To-Market & Growth Campaign Strategy

## 1. Positioning & Core Narrative

- **One-Liner:** Native Metal animated wallpapers for macOS — 56 GPU-rendered worlds, mouse-reactive physics, up to **240 Hz**.
- **Hero Hook:** *"Your Mac has a monster GPU. Stop wasting it on a static JPEG."*
- **Key Differentiators vs. Competitors (Wallpaper Engine / Dynamic Wallpaper / Electron clones):**
  1. **100% Native Swift 6 + Metal** — Zero Electron bloat, zero gigabyte MP4 compression artifacts, crisp at 5K Studio Display & 6K Pro Display XDR.
  2. **Tactile Mouse-Reactive Physics** — Wipe condensation off rainy neon glass, tilt a Gargantua black hole, steer a hyperspace tunnel, and pull lightning bolts toward your cursor.
  3. **Up to 240 Hz + Triple Buffering** — Built for MacBook Pro 120 Hz ProMotion and external 144 Hz / 240 Hz OLED monitors.
  4. **Battery-Smart by Design** — Auto-pauses on sleep, screen lock, Low Power Mode, or optional battery mode.
  5. **Fair Indie Pricing** — Free tier that genuinely delights, plus a **$9.99 one-time Lifetime Pro** option (no forced subscriptions).

---

## 2. Target Audience (ICPs)

| Segment | Pain Point | Converting Feature | Channel |
| --- | --- | --- | --- |
| **Desk-Setup & OLED Enthusiasts** | Static wallpapers cause OLED burn-in anxiety; video loops look compressed at 4K/240Hz | 240 Hz triple-buffered Metal shaders, Gargantua Black Hole, Neon Rain | `r/macsetups`, `r/battlestations`, YouTube Shorts, TikTok |
| **macOS Power Users & Developers** | Existing wallpaper apps use 1GB+ RAM, drain battery, or break Mission Control/Spaces | Native Swift/Metal, menu-bar mode, Low Power Mode auto-pause, Matrix/Zen shaders | `r/macapps`, Hacker News (Show HN), Product Hunt, X |
| **Creators & Streamers** | Want subtle motion backdrops behind desktop recordings & coding videos | Mouse-reactive physics, brightness/vibrance sliders, custom MP4/MOV video loops | YouTube tech reviewers, X creator community |

---

## 3. Freemium-to-Pro Monetization Funnel

- **Free Tier ($0 Forever):**
  - 18 curated flagship Metal wallpapers across Space, Sci-Fi, Atmosphere, Abstract, and Minimal
  - Up to 60 Hz, Eco & Balanced quality, single display, full speed/brightness/vibrance controls
- **7-Day Full-Access Pro Trial (In-App, Zero Friction):**
  - Triggered when clicking any Pro badge (`120–240Hz`, `Mouse Physics`, `Retina`, `Multi-Monitor`, `Custom Video`, or 38 `PRO` wallpapers)
  - Lets users *feel* 240 Hz mouse-reactive physics on their own screen — once they feel Neon Rain glass wiping and 120/240 Hz ProMotion, downgrading feels noticeable.
- **LuminaWall Pro Pricing:**
  - **Lifetime Pro — $9.99 one-time** *(Anchored as "Best Value" — Mac indie buyers strongly prefer one-time purchases)*
  - **Monthly Pro — $2.99 / mo** *(Price anchor that makes $9.99 Lifetime an obvious 3.3-month payback)*
- **Checkout & Fulfillment:**
  - Direct web sales via **LemonSqueezy / Gumroad** generating verified offline `LUMINA-PRO-XXXX-YYYY` license keys (zero Apple 30% cut, instant activation via `ProLicenseValidator`).
  - Optional Mac App Store build wired to StoreKit 2 (`com.luminawall.pro.lifetime`, `com.luminawall.pro.monthly`).

---

## 4. 4-Week Launch Calendar

### Week 1 — Pre-Launch Assets & Teaser Loop
- Record three **15-second 60fps screen captures** (cursor wiping Neon Rain glass, lightning following cursor in Supercell Storm, steering Hyperspace Warp).
- Publish [LANDING_PAGE.html](LANDING_PAGE.html) on GitHub Pages / custom domain (`luminawall.app`).
- Post 2 "building in public" Metal shader demos on X & `r/macapps` asking for feedback (drives organic early testers).
- Seed free lifetime Pro keys (`LUMINA-PRO-...`) to 15 macOS / desk-setup micro-creators (10k–150k followers on TikTok/YouTube).

### Week 2 — Coordinated Launch Day (Tuesday 12:01 AM PT)
- **Product Hunt Launch:** Ship with animated GIF thumbnail showing Neon Rain wipe + Black Hole cursor tilt.
- **Reddit Wave:** Post tailored stories in `r/macapps` (indie dev angle + free giveaway keys in comments) and `r/macsetups` (aesthetic desk photo running Gargantua / Zen Kintsugi).
- **X / Twitter Thread:** Drop 6-post visual launch thread with side-by-side "static wallpaper vs. 240Hz mouse-reactive Metal" clip.
- **Show HN:** Technical breakdown post: *"Show HN: LuminaWall – Native Swift 6 + Metal 240Hz mouse-reactive desktop wallpapers for macOS"*.

### Week 3 — Viral Short-Form Distribution
- Publish 3 Reels / TikToks / YouTube Shorts (scripts in [SOCIAL_AND_LAUNCH_COPY.md](SOCIAL_AND_LAUNCH_COPY.md)).
- Pitch macOS newsletters (*MacStories*, *9to5Mac Indie App Spotlight*, *The Sweet Setup*, *Setapp blog*).

### Week 4 — Conversion Optimization & Retention
- Track paywall trigger rates by feature (`highRefreshRate` vs `mousePhysics` vs `proWallpapers`) to learn which Pro feature converts best.
- Launch **"Launch Week 30% Off"** coupon or referral perk ("Share a 10s desktop clip tagging @LuminaWall for a free Pro key").

---

## 5. Target Launch KPIs (First 30 Days)

- **Downloads (Free):** 5,000+
- **Trial Activation Rate:** 25–35% of active users
- **Trial → Paid Conversion:** 12–18%
- **Plan Mix:** ~80% Lifetime ($9.99), ~20% Monthly ($2.99)
- **Target Month-1 Revenue:** $1,500 – $3,000+ from organic launch alone

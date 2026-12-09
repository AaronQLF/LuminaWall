import Foundation

enum ShaderCatalogWorlds {
    static func item(
        _ id: String,
        _ name: String,
        _ subtitle: String,
        _ category: WallpaperCategory,
        _ shader: String,
        _ c1: RGBColor,
        _ c2: RGBColor,
        _ c3: RGBColor,
        seed: Float,
        params: (Float, Float, Float, Float) = (0.5, 0.5, 0.5, 0.5),
        speed: Float = 1.0,
        time: Float = 14.0,
        pro: Bool = true,
        tags: [String]
    ) -> WallpaperItem {
        WallpaperItem(
            id: id,
            name: name,
            subtitle: subtitle,
            category: category,
            source: .shader(functionName: shader),
            palette: WallpaperPalette(primary: c1, secondary: c2, tertiary: c3),
            theme: ShaderThemeConfig(
                seed: seed,
                variant: 0.0,
                intensity: 1.0,
                paramX: params.0,
                paramY: params.1,
                paramZ: params.2,
                paramW: params.3
            ),
            defaultSpeed: speed,
            previewTime: time,
            isPro: pro,
            tags: tags
        )
    }

    /// 56 hand-crafted Space, Sci-Fi, Abstract, Atmosphere & Minimal wallpapers across 13 GPU shaders.
    static let wallpapers: [WallpaperItem] = [
        // --- Liquid Silk (5) ---
        item("liquid-silk", "Liquid Silk Sapphire", "Iridescent satin folds in electric cyan, magenta, and deep indigo", .abstract, "wallpaper_liquid_silk",
             RGBColor(0.08, 0.68, 0.95), RGBColor(0.92, 0.18, 0.56), RGBColor(0.12, 0.08, 0.34), seed: 0.0, params: (0.4, 0.0, 0.5, 0.5), time: 18.0, pro: false, tags: ["silk", "fluid", "macOS", "satin"]),
        item("liquid-silk-rosegold", "Rose Gold Satin", "Warm champagne silk ribbons flowing over velvet plum shadows", .abstract, "wallpaper_liquid_silk",
             RGBColor(1.0, 0.72, 0.56), RGBColor(0.94, 0.32, 0.54), RGBColor(0.20, 0.08, 0.18), seed: 2.5, params: (0.6, 0.4, 0.5, 0.5), time: 14.0, tags: ["silk", "rose gold", "luxury", "warm"]),
        item("liquid-silk-emerald", "Emerald Velvet Flow", "Lush jade and turquoise liquid satin shimmering in slow motion", .abstract, "wallpaper_liquid_silk",
             RGBColor(0.10, 0.92, 0.64), RGBColor(0.10, 0.56, 0.84), RGBColor(0.04, 0.16, 0.18), seed: 5.1, params: (0.3, 0.8, 0.5, 0.5), time: 16.0, tags: ["silk", "emerald", "green", "velvet"]),
        item("liquid-silk-obsidian", "Obsidian Chrome", "Sleek liquid silver and steel-blue waves gliding across dark obsidian", .minimal, "wallpaper_liquid_silk",
             RGBColor(0.68, 0.78, 0.92), RGBColor(0.36, 0.44, 0.58), RGBColor(0.08, 0.10, 0.16), seed: 7.4, params: (0.5, 1.2, 0.5, 0.5), time: 12.0, pro: false, tags: ["chrome", "silver", "dark", "minimal"]),
        item("liquid-silk-sunset", "Sunset Peach Silk", "Glowing tangerine, coral, and royal violet satin waves", .abstract, "wallpaper_liquid_silk",
             RGBColor(1.0, 0.52, 0.24), RGBColor(0.88, 0.24, 0.62), RGBColor(0.16, 0.06, 0.28), seed: 9.8, params: (0.7, 0.2, 0.5, 0.5), time: 20.0, tags: ["silk", "sunset", "orange", "vibrant"]),

        // --- Deep Cosmos Nebula (5) ---
        item("cosmos-nebula", "Orion Violet Nebula", "Volumetric cosmic gas clouds with sparkling parallax starfields", .space, "wallpaper_cosmos_nebula",
             RGBColor(0.52, 0.16, 0.82), RGBColor(0.08, 0.66, 0.84), RGBColor(0.95, 0.26, 0.56), seed: 0.0, time: 22.0, pro: false, tags: ["nebula", "galaxy", "stars", "space"]),
        item("cosmos-carina-gold", "Carina Gold Pillars", "Amber stellar nurseries and dusty golden pillars of creation", .space, "wallpaper_cosmos_nebula",
             RGBColor(1.0, 0.64, 0.24), RGBColor(0.22, 0.52, 0.86), RGBColor(0.88, 0.28, 0.24), seed: 2.8, time: 16.0, tags: ["carina", "jwst", "gold", "space"]),
        item("cosmos-lagoon-teal", "Lagoon Teal Cosmos", "Bioluminescent emerald and deep azure interstellar clouds", .space, "wallpaper_cosmos_nebula",
             RGBColor(0.08, 0.88, 0.78), RGBColor(0.12, 0.36, 0.88), RGBColor(0.36, 0.94, 0.62), seed: 5.4, time: 19.0, pro: false, tags: ["nebula", "teal", "emerald", "space"]),
        item("cosmos-rosette-crimson", "Crimson Rosette Cloud", "Glowing ruby hydrogen clouds swirling across deep velvet space", .space, "wallpaper_cosmos_nebula",
             RGBColor(0.96, 0.20, 0.38), RGBColor(0.58, 0.14, 0.68), RGBColor(1.0, 0.54, 0.24), seed: 7.7, time: 13.0, tags: ["nebula", "crimson", "red", "galaxy"]),
        item("cosmos-andromeda-ice", "Andromeda Ice Drift", "Glacial sapphire star clusters veiled in crystalline silver mist", .space, "wallpaper_cosmos_nebula",
             RGBColor(0.28, 0.68, 1.0), RGBColor(0.42, 0.28, 0.88), RGBColor(0.72, 0.88, 1.0), seed: 9.5, time: 25.0, tags: ["andromeda", "blue", "stars", "ice"]),

        // --- Neon Rain on Glass (5) ---
        item("cyberpunk-rain", "Neon Rain Midnight", "Midnight raindrops refracting cyan and magenta city bokeh on glass", .atmosphere, "wallpaper_cyberpunk_rain",
             RGBColor(0.06, 0.88, 1.0), RGBColor(0.98, 0.16, 0.60), RGBColor(0.98, 0.58, 0.16), seed: 0.0, time: 9.5, pro: false, tags: ["rain", "city", "bokeh", "cyberpunk"]),
        item("rain-lofi-cafe", "Lo-Fi Warm Cafe Rain", "Cozy amber streetlamps and soft raindrops sliding down a cafe window", .atmosphere, "wallpaper_cyberpunk_rain",
             RGBColor(1.0, 0.68, 0.26), RGBColor(0.92, 0.38, 0.22), RGBColor(0.32, 0.20, 0.18), seed: 2.6, time: 14.0, tags: ["rain", "lofi", "cozy", "amber", "study"]),
        item("rain-vaporwave-pink", "Vaporwave Pink Drizzle", "Dreamy cotton-candy magenta and turquoise bokeh behind wet glass", .atmosphere, "wallpaper_cyberpunk_rain",
             RGBColor(1.0, 0.34, 0.78), RGBColor(0.22, 0.88, 0.96), RGBColor(0.54, 0.22, 0.88), seed: 5.3, time: 11.5, tags: ["rain", "vaporwave", "pink", "aesthetic"]),
        item("rain-emerald-storm", "Emerald Night Window", "Cool jade and sapphire raindrops streaming across dark city glass", .atmosphere, "wallpaper_cyberpunk_rain",
             RGBColor(0.12, 0.92, 0.68), RGBColor(0.16, 0.56, 0.98), RGBColor(0.08, 0.22, 0.32), seed: 7.9, time: 16.0, tags: ["rain", "green", "calm", "night"]),
        item("rain-crimson-alley", "Crimson Ramen Alley", "Glowing lantern-red and gold bokeh glistening through midnight rain", .atmosphere, "wallpaper_cyberpunk_rain",
             RGBColor(1.0, 0.24, 0.28), RGBColor(1.0, 0.72, 0.22), RGBColor(0.24, 0.08, 0.16), seed: 9.4, time: 18.5, tags: ["rain", "tokyo", "red", "warm"]),

        // --- Solar Eclipse Corona (4) ---
        item("solar-corona", "Solar Eclipse Gold", "Blazing golden-amber coronal plasma filaments framing a dark eclipse", .space, "wallpaper_solar_corona",
             RGBColor(1.0, 0.58, 0.14), RGBColor(0.88, 0.18, 0.06), RGBColor(0.06, 0.05, 0.08), seed: 0.0, params: (0.0, 0.5, 0.5, 0.5), time: 11.0, pro: false, tags: ["sun", "eclipse", "gold", "dark mode"]),
        item("solar-blue-supergiant", "Blue Supergiant Corona", "Blinding electric sapphire plasma flares bursting around a dark core", .space, "wallpaper_solar_corona",
             RGBColor(0.22, 0.78, 1.0), RGBColor(0.12, 0.28, 0.92), RGBColor(0.04, 0.06, 0.14), seed: 3.4, params: (0.4, 0.5, 0.5, 0.5), time: 15.0, tags: ["star", "blue", "eclipse", "space"]),
        item("solar-blood-eclipse", "Blood Moon Eclipse", "Dramatic crimson and scarlet coronal fire radiating into obsidian space", .space, "wallpaper_solar_corona",
             RGBColor(1.0, 0.20, 0.24), RGBColor(0.68, 0.06, 0.18), RGBColor(0.08, 0.02, 0.04), seed: 6.2, params: (0.8, 0.5, 0.5, 0.5), time: 18.0, tags: ["blood moon", "red", "eclipse", "dark"]),
        item("solar-emerald-quasar", "Emerald Quasar Ring", "Hyper-energetic jade plasma plumes curling around a cosmic void", .space, "wallpaper_solar_corona",
             RGBColor(0.14, 0.98, 0.62), RGBColor(0.06, 0.54, 0.58), RGBColor(0.03, 0.08, 0.08), seed: 8.9, params: (1.2, 0.5, 0.5, 0.5), time: 13.5, tags: ["quasar", "emerald", "green", "space"]),

        // --- Zen Marble Ink (4) ---
        item("zen-ink", "Zen Kintsugi Indigo", "Flowing suminagashi indigo swirls veined with shimmering kintsugi gold", .minimal, "wallpaper_zen_ink",
             RGBColor(0.18, 0.28, 0.44), RGBColor(0.96, 0.74, 0.32), RGBColor(0.82, 0.79, 0.74), seed: 0.0, time: 24.0, pro: false, tags: ["marble", "gold", "zen", "minimal"]),
        item("zen-jade-gold", "Jade & Gold Marble", "Serene imperial jade fluid marbling accented with molten gold veins", .minimal, "wallpaper_zen_ink",
             RGBColor(0.10, 0.34, 0.28), RGBColor(1.0, 0.80, 0.34), RGBColor(0.76, 0.84, 0.80), seed: 3.2, time: 18.0, tags: ["jade", "green", "gold", "marble"]),
        item("zen-obsidian-rose", "Obsidian Rose Quartz", "Smoky charcoal silk marble traced with rose-gold mineral seams", .minimal, "wallpaper_zen_ink",
             RGBColor(0.24, 0.16, 0.26), RGBColor(1.0, 0.58, 0.64), RGBColor(0.86, 0.76, 0.78), seed: 6.5, time: 21.0, tags: ["rose", "quartz", "marble", "elegant"]),
        item("zen-crimson-lacquer", "Crimson Lacquer Ink", "Deep vermilion and sumi-black swirling liquid lacquer with gold leaf", .minimal, "wallpaper_zen_ink",
             RGBColor(0.38, 0.10, 0.14), RGBColor(1.0, 0.76, 0.28), RGBColor(0.84, 0.72, 0.64), seed: 9.1, time: 15.0, tags: ["lacquer", "red", "japan", "gold"]),

        // --- Synthwave Horizon (5) ---
        item("synthwave-horizon", "Synthwave Horizon", "Infinite glowing neon grid racing toward a segmented retro sunset", .sciFi, "wallpaper_synthwave_horizon",
             RGBColor(0.98, 0.22, 0.62), RGBColor(0.10, 0.88, 1.0), RGBColor(1.0, 0.76, 0.24), seed: 0.0, time: 8.0, pro: false, tags: ["synthwave", "outrun", "retro", "grid"]),
        item("synthwave-miami-cyan", "Outrun Miami Cyan", "Electric turquoise highway streaking beneath a pastel coral sun", .sciFi, "wallpaper_synthwave_horizon",
             RGBColor(0.16, 0.92, 0.96), RGBColor(1.0, 0.32, 0.72), RGBColor(1.0, 0.68, 0.52), seed: 2.7, time: 12.0, pro: false, tags: ["miami", "cyan", "retro", "80s"]),
        item("synthwave-bloodmoon", "Cyber Grid Bloodmoon", "Crimson laser highway blazing toward a molten scarlet horizon", .sciFi, "wallpaper_synthwave_horizon",
             RGBColor(1.0, 0.18, 0.28), RGBColor(1.0, 0.54, 0.16), RGBColor(1.0, 0.82, 0.32), seed: 5.1, time: 15.0, tags: ["red", "retro", "cyber", "dark"]),
        item("synthwave-gold-coast", "Retrowave Gold Coast", "Warm golden sunset reflections over a deep indigo wireframe road", .sciFi, "wallpaper_synthwave_horizon",
             RGBColor(1.0, 0.56, 0.18), RGBColor(0.58, 0.34, 1.0), RGBColor(1.0, 0.90, 0.38), seed: 7.6, time: 10.5, tags: ["gold", "sunset", "synthwave"]),
        item("synthwave-emerald-grid", "Laser Vector Emerald", "Classic 80s arcade green vector horizon pulsing with cyber glow", .sciFi, "wallpaper_synthwave_horizon",
             RGBColor(0.12, 0.96, 0.58), RGBColor(0.10, 0.74, 1.0), RGBColor(0.76, 1.0, 0.42), seed: 9.3, time: 17.0, tags: ["arcade", "green", "vector", "retro"]),

        // --- Prism Fluted Glass (4) ---
        item("prism-caustics", "Prism Fluted Spectrum", "Spectral chromatic light waves refracting through fluted glass", .abstract, "wallpaper_prism_caustics",
             RGBColor(0.24, 0.86, 1.0), RGBColor(0.96, 0.30, 0.78), RGBColor(0.08, 0.10, 0.20), seed: 0.0, params: (0.4, 0.0, 0.5, 0.5), time: 15.0, pro: false, tags: ["glass", "prism", "rainbow", "modern"]),
        item("prism-nordic-ice", "Nordic Ice Crystal", "Cool glacial blue and silver light gliding across vertical crystal ribs", .abstract, "wallpaper_prism_caustics",
             RGBColor(0.46, 0.88, 1.0), RGBColor(0.72, 0.78, 1.0), RGBColor(0.06, 0.12, 0.22), seed: 3.3, params: (0.7, 0.3, 0.5, 0.5), time: 12.0, tags: ["ice", "crystal", "blue", "clean"]),
        item("prism-rose-quartz", "Rose Quartz Glass", "Silky rose-gold and orchid light ribbons diffused through frosted glass", .abstract, "wallpaper_prism_caustics",
             RGBColor(1.0, 0.54, 0.68), RGBColor(1.0, 0.78, 0.42), RGBColor(0.14, 0.08, 0.16), seed: 6.4, params: (0.2, 0.6, 0.5, 0.5), time: 18.0, tags: ["rose", "pink", "glass", "warm"]),
        item("prism-cathedral-jade", "Emerald Cathedral Glass", "Luminous jade and golden sunbeams refracting through ribbed glass", .abstract, "wallpaper_prism_caustics",
             RGBColor(0.14, 0.96, 0.66), RGBColor(0.96, 0.84, 0.32), RGBColor(0.05, 0.14, 0.12), seed: 8.9, params: (0.55, 0.9, 0.5, 0.5), time: 20.0, tags: ["emerald", "glass", "gold", "abstract"]),

        // --- Volcanic Embers (4) ---
        item("ember-drift", "Volcanic Embers", "Luminous golden sparks rising smoothly through warm obsidian twilight", .atmosphere, "wallpaper_ember_drift",
             RGBColor(1.0, 0.48, 0.10), RGBColor(0.78, 0.12, 0.04), RGBColor(0.08, 0.03, 0.04), seed: 0.0, time: 13.0, pro: false, tags: ["fire", "sparks", "warm", "cozy"]),
        item("ember-blue-plasma", "Blue Plasma Sparks", "Electric cobalt and cyan energy motes ascending through dark mist", .atmosphere, "wallpaper_ember_drift",
             RGBColor(0.16, 0.86, 1.0), RGBColor(0.14, 0.28, 0.92), RGBColor(0.03, 0.05, 0.14), seed: 3.1, time: 16.0, pro: false, tags: ["plasma", "blue", "sparks", "sci-fi"]),
        item("ember-golden-forge", "Golden Forge Sparks", "Radiant gold leaf sparks drifting up from a glowing amber hearth", .atmosphere, "wallpaper_ember_drift",
             RGBColor(1.0, 0.82, 0.24), RGBColor(0.88, 0.42, 0.08), RGBColor(0.10, 0.06, 0.03), seed: 6.0, time: 19.0, tags: ["gold", "sparks", "warm", "fire"]),
        item("ember-amethyst-ash", "Amethyst Magic Ash", "Enchanted violet and magenta arcane sparks rising through midnight haze", .atmosphere, "wallpaper_ember_drift",
             RGBColor(0.96, 0.34, 0.88), RGBColor(0.46, 0.12, 0.78), RGBColor(0.08, 0.03, 0.14), seed: 8.7, time: 11.0, tags: ["magic", "violet", "sparks", "fantasy"]),

        // --- Digital Rain (4) ---
        item("digital-rain", "Emerald Matrix", "Layered cybernetic glyph cascades with crisp phosphor glow", .sciFi, "wallpaper_digital_rain",
             RGBColor(0.10, 0.96, 0.52), RGBColor(0.04, 0.44, 0.24), RGBColor(0.02, 0.06, 0.05), seed: 0.0, time: 10.0, pro: false, tags: ["matrix", "code", "green", "hacker"]),
        item("digital-rain-cyan", "Cyber Cyan Code", "Ice-blue holographic data streams pouring down a dark terminal", .sciFi, "wallpaper_digital_rain",
             RGBColor(0.12, 0.90, 1.0), RGBColor(0.06, 0.38, 0.72), RGBColor(0.02, 0.05, 0.10), seed: 3.5, time: 14.0, tags: ["matrix", "cyan", "cyber", "code"]),
        item("digital-rain-crimson", "Crimson Override", "Alert-red cascading neural code streams pulsing with neon intensity", .sciFi, "wallpaper_digital_rain",
             RGBColor(1.0, 0.22, 0.32), RGBColor(0.58, 0.06, 0.16), RGBColor(0.08, 0.02, 0.03), seed: 6.3, time: 17.0, tags: ["matrix", "red", "cyber", "dark"]),
        item("digital-rain-gold", "Golden Ghost Code", "Luminous gold cipher streams cascading through obsidian glass", .sciFi, "wallpaper_digital_rain",
             RGBColor(1.0, 0.80, 0.24), RGBColor(0.56, 0.34, 0.08), RGBColor(0.06, 0.04, 0.02), seed: 8.8, time: 12.0, tags: ["matrix", "gold", "cipher", "luxury"]),

        // --- Gargantua Black Hole (4 — Pro Exclusive Showstopper Series) ---
        item("blackhole-gargantua", "Gargantua Accretion Disk", "Relativistic golden plasma warped by gravitational lensing around a black hole", .space, "wallpaper_black_hole",
             RGBColor(1.0, 0.68, 0.26), RGBColor(0.86, 0.28, 0.08), RGBColor(0.04, 0.03, 0.06), seed: 1.0, params: (0.2, 0.5, 0.5, 0.5), time: 12.0, tags: ["black hole", "interstellar", "space", "gold"]),
        item("blackhole-quantum-blue", "Quantum Blue Singularity", "Blazing cyan-sapphire relativistic halo bending distant starlight", .space, "wallpaper_black_hole",
             RGBColor(0.22, 0.88, 1.0), RGBColor(0.14, 0.34, 0.94), RGBColor(0.03, 0.05, 0.12), seed: 3.8, params: (0.5, 0.5, 0.5, 0.5), time: 16.0, tags: ["black hole", "blue", "quantum", "space"]),
        item("blackhole-violet-void", "Violet Void Horizon", "Amethyst and magenta accretion rings spiraling into an event horizon", .space, "wallpaper_black_hole",
             RGBColor(0.84, 0.32, 1.0), RGBColor(0.38, 0.12, 0.78), RGBColor(0.05, 0.02, 0.10), seed: 6.4, params: (0.8, 0.5, 0.5, 0.5), time: 19.0, tags: ["black hole", "violet", "purple", "space"]),
        item("blackhole-crimson-quasar", "Crimson Event Horizon", "Molten scarlet plasma swirling furiously around a dark singularity", .space, "wallpaper_black_hole",
             RGBColor(1.0, 0.26, 0.24), RGBColor(0.68, 0.08, 0.20), RGBColor(0.06, 0.02, 0.04), seed: 9.1, params: (0.0, 0.5, 0.5, 0.5), time: 14.0, tags: ["black hole", "red", "quasar", "space"]),

        // --- Supercell Lightning Storm (4 — Pro Exclusive Showstopper Series) ---
        item("storm-midnight-supercell", "Midnight Supercell", "Branching electric-blue lightning illuminating rolling storm thunderheads", .atmosphere, "wallpaper_storm_lightning",
             RGBColor(0.56, 0.82, 1.0), RGBColor(0.22, 0.36, 0.68), RGBColor(0.06, 0.09, 0.18), seed: 1.3, time: 6.2, tags: ["storm", "lightning", "thunder", "rain"]),
        item("storm-violet-tempest", "Violet Plasma Tempest", "Dramatic ultraviolet lightning forks tearing through midnight storm clouds", .atmosphere, "wallpaper_storm_lightning",
             RGBColor(0.84, 0.46, 1.0), RGBColor(0.38, 0.16, 0.64), RGBColor(0.08, 0.04, 0.16), seed: 3.9, time: 7.7, tags: ["storm", "violet", "lightning", "dramatic"]),
        item("storm-monsoon-teal", "Monsoon Ocean Storm", "Turquoise sheet lightning flashing over brooding monsoon squalls", .atmosphere, "wallpaper_storm_lightning",
             RGBColor(0.28, 0.96, 0.88), RGBColor(0.10, 0.42, 0.52), RGBColor(0.04, 0.10, 0.14), seed: 6.7, time: 9.3, tags: ["storm", "monsoon", "teal", "rain"]),
        item("storm-volcanic-ash", "Volcanic Ash Lightning", "Dirty-thunderstorm crimson lightning cracking across dark volcanic plumes", .atmosphere, "wallpaper_storm_lightning",
             RGBColor(1.0, 0.54, 0.24), RGBColor(0.64, 0.18, 0.14), RGBColor(0.10, 0.04, 0.04), seed: 9.2, time: 10.8, tags: ["storm", "volcano", "lightning", "orange"]),

        // --- Hyperspace Quantum Warp Tunnel (4 — Pro Exclusive Showstopper Series) ---
        item("warp-hyperspace", "Hyperspace Star Warp", "High-speed cyan and sapphire star streaks rushing through a warp tunnel", .sciFi, "wallpaper_quantum_tunnel",
             RGBColor(0.14, 0.88, 1.0), RGBColor(0.32, 0.36, 1.0), RGBColor(0.04, 0.06, 0.18), seed: 1.4, params: (0.3, 0.5, 0.5, 0.5), time: 10.0, tags: ["hyperspace", "warp", "tunnel", "sci-fi"]),
        item("warp-neon-wormhole", "Cyber Neon Wormhole", "Twisting hot-magenta and electric-cyan energy vortex accelerating endlessly", .sciFi, "wallpaper_quantum_tunnel",
             RGBColor(1.0, 0.20, 0.68), RGBColor(0.10, 0.90, 1.0), RGBColor(0.08, 0.03, 0.18), seed: 3.9, params: (0.7, 0.5, 0.5, 0.5), time: 13.0, tags: ["wormhole", "neon", "tunnel", "cyberpunk"]),
        item("warp-golden-tesseract", "Golden Tesseract Flow", "Radiant amber and gold dimensional light streams folding inward", .sciFi, "wallpaper_quantum_tunnel",
             RGBColor(1.0, 0.76, 0.24), RGBColor(0.92, 0.34, 0.16), RGBColor(0.10, 0.05, 0.04), seed: 6.5, params: (0.5, 0.5, 0.5, 0.5), time: 16.0, tags: ["gold", "tesseract", "warp", "abstract"]),
        item("warp-emerald-vortex", "Quantum Jade Vortex", "Hyper-luminous emerald plasma ribbons spiraling into a deep core", .sciFi, "wallpaper_quantum_tunnel",
             RGBColor(0.12, 0.98, 0.64), RGBColor(0.12, 0.52, 0.92), RGBColor(0.03, 0.10, 0.12), seed: 9.0, params: (0.9, 0.5, 0.5, 0.5), time: 19.0, tags: ["emerald", "vortex", "quantum", "green"]),

        // --- Sacred Geometry Mandala (4) ---
        item("mandala-celestial-gold", "Celestial Gold Mandala", "Blooming sacred geometry filigree spinning in warm royal gold and indigo", .abstract, "wallpaper_kaleidoscope_dream",
             RGBColor(1.0, 0.78, 0.28), RGBColor(0.42, 0.28, 0.92), RGBColor(0.06, 0.05, 0.16), seed: 1.2, params: (0.35, 0.2, 0.5, 0.5), time: 14.0, pro: false, tags: ["mandala", "gold", "sacred geometry", "kaleidoscope"]),
        item("mandala-neon-lotus", "Neon Lotus Kaleidoscope", "Hypnotic magenta and cyan stained-glass petals blooming symmetrically", .abstract, "wallpaper_kaleidoscope_dream",
             RGBColor(1.0, 0.26, 0.68), RGBColor(0.12, 0.92, 1.0), RGBColor(0.08, 0.04, 0.18), seed: 3.6, params: (0.65, 0.5, 0.5, 0.5), time: 18.0, tags: ["lotus", "kaleidoscope", "neon", "abstract"]),
        item("mandala-arctic-crystal", "Arctic Crystal Symmetry", "Crystalline 12-fold snowflake geometry glittering in silver and cobalt", .abstract, "wallpaper_kaleidoscope_dream",
             RGBColor(0.42, 0.90, 1.0), RGBColor(0.56, 0.62, 1.0), RGBColor(0.04, 0.08, 0.18), seed: 6.1, params: (1.0, 0.7, 0.5, 0.5), time: 11.0, tags: ["crystal", "snowflake", "geometry", "blue"]),
        item("mandala-astral-emerald", "Astral Emerald Bloom", "Radiant jade and violet fractal filigree unfolding in slow symmetry", .abstract, "wallpaper_kaleidoscope_dream",
             RGBColor(0.14, 0.96, 0.68), RGBColor(0.68, 0.28, 0.98), RGBColor(0.04, 0.10, 0.14), seed: 8.8, params: (0.0, 0.9, 0.5, 0.5), time: 21.0, tags: ["fractal", "mandala", "emerald", "abstract"])
    ]
}

// Sharpening Sherpa — shared Tailwind theme.
// Loaded AFTER the Tailwind CDN script (which initializes window.tailwind),
// so this file overrides the default theme. Source-of-truth raw values
// live in tokens.css; this file maps them onto Tailwind utility names.
//
// Rule for this project: every color, size, radius, shadow, and tracking
// reference resolves to a NAMED token below. No bracket-arbitrary syntax
// in markup (no `bg-[#abc]`, no `text-[14px]`, no `tracking-[-0.04em]`).

window.tailwind = window.tailwind || {};
window.tailwind.config = {
  theme: {
    extend: {
      colors: {
        // ── Surfaces (warm parchment) ────────────────────────────────
        canvas:         "#ECE6D9",
        app:            "#F6F2EA",
        "app-2":        "#EFEAE0",
        surface:        "#FFFFFF",
        "surface-sunk": "#F2EEE5",

        // Inverse-on-steel parchment + alphas (used inside steel-deep card)
        parchment: {
          DEFAULT: "#F4EFE5",
          85: "rgba(244,239,229,0.85)",
          70: "rgba(244,239,229,0.70)",
          65: "rgba(244,239,229,0.65)",
          60: "rgba(244,239,229,0.60)",
          55: "rgba(244,239,229,0.55)",
          16: "rgba(244,239,229,0.16)",
        },

        // ── Ink ──────────────────────────────────────────────────────
        ink: {
          DEFAULT: "#1B1E22",
          2:       "#2C3036",
          muted:   "#6B6962",
          soft:    "#98948B",
        },
        hairline:    "rgba(27,30,34,0.08)",
        "hairline-2":"rgba(27,30,34,0.14)",
        "ink-04":    "rgba(27,30,34,0.04)",
        "ink-05":    "rgba(27,30,34,0.05)",
        "ink-06":    "rgba(27,30,34,0.06)",
        "ink-07":    "rgba(27,30,34,0.07)",
        "ink-10":    "rgba(27,30,34,0.10)",
        "ink-18":    "rgba(27,30,34,0.18)",
        "ink-20":    "rgba(27,30,34,0.20)",
        "ink-30":    "rgba(27,30,34,0.30)",
        "ink-42":    "rgba(27,30,34,0.42)",
        "ink-55":    "rgba(27,30,34,0.55)",

        // ── Steel (data accent) ──────────────────────────────────────
        steel: {
          DEFAULT: "#426E8A",
          deep:    "#2B4D63",
          darker:  "#1F3B4F",
          tint:    "#E1EBF1",
        },

        // ── Brass (craft accent — sparingly) ─────────────────────────
        brass: {
          DEFAULT:    "#A6822C",
          tint:       "#F1E9D2",
          "tint-ring":"rgba(166,130,44,0.18)",
          ink:        "#5E4914",
          "ink-soft": "#7A6326",
        },

        // ── Signal ───────────────────────────────────────────────────
        good: {
          DEFAULT: "#5E8F66",
          tint:    "#DCE8DC",
          "tint-40": "rgba(94,143,102,0.40)",
          "tint-22": "rgba(94,143,102,0.22)",
          halo:      "rgba(94,143,102,0.16)",
          glow:      "rgba(94,143,102,0.55)",
        },
        warn: {
          DEFAULT: "#C58A2D",
          tint:    "rgba(197,138,45,0.14)",
        },
        bad: {
          DEFAULT: "#B65447",
          "tint-32": "rgba(182,84,71,0.32)",
          glow:      "rgba(182,84,71,0.55)",
        },

        // tab-bar background (parchment with translucency)
        "app-glass": "rgba(246,242,234,0.92)",
      },

      fontFamily: {
        ui:   ["Geist", "Söhne", "-apple-system", "system-ui", "sans-serif"],
        mono: ['"Geist Mono"', '"JetBrains Mono"', "ui-monospace", "monospace"],
      },

      // Type scale — every numeric size used in the app gets a semantic name
      // so we never reach for text-[Npx] in markup.
      fontSize: {
        "meta":       ["9px",    { lineHeight: "1" }],
        "meta-2":     ["9.5px",  { lineHeight: "1.3" }],
        "meta-lg":    ["10px",   { lineHeight: "1.4" }],
        "kicker-sm":  ["10.5px", { lineHeight: "1.4" }],
        "label":      ["11px",   { lineHeight: "1.45" }],
        "kicker":     ["11.5px", { lineHeight: "1.4" }],
        "caption":    ["12px",   { lineHeight: "1.45" }],
        "tab":        ["12.5px", { lineHeight: "1.45" }],
        "body-sm":    ["13px",   { lineHeight: "1.5" }],
        "body-2":     ["13.5px", { lineHeight: "1.55" }],
        "body":       ["14px",   { lineHeight: "1.5" }],
        "btn":        ["14.5px", { lineHeight: "1.4" }],
        "body-lg":    ["15px",   { lineHeight: "1.6" }],
        "body-xl":    ["16px",   { lineHeight: "1.55" }],
        "h3":         ["17px",   { lineHeight: "1.3" }],
        "h2":         ["22px",   { lineHeight: "1.25" }],
        "h2-lg":      ["24px",   { lineHeight: "1.25" }],
        "h2-xl":      ["26px",   { lineHeight: "1.2" }],
        "num-md":     ["28px",   { lineHeight: "1" }],
        "h1":         ["30px",   { lineHeight: "1.15" }],
        "h1-lg":      ["36px",   { lineHeight: "1.1" }],
        "num-lg":     ["48px",   { lineHeight: "1" }],
        "display":    ["56px",   { lineHeight: "1.05" }],
        "num-2xl":    ["64px",   { lineHeight: "1" }],
        "display-lg": ["78px",   { lineHeight: "1" }],
      },

      // Add the two screen gutter values (18, 22) that fall between
      // Tailwind's default 4 (16) and 6 (24).
      spacing: {
        "4.5":  "18px",
        "5.5":  "22px",
        "13":   "52px",
        "14.5": "58px",
      },

      borderRadius: {
        // Sherpa-specific tiers
        "tight":  "4px",
        "sm-2":   "10px",   // small thumbnail
        "md-2":   "12px",
        "lg-2":   "14px",
        "xl-2":   "16px",   // shortcut card
        "2xl-2":  "18px",   // standard card / list-card
        "4xl":    "22px",   // hero card
      },

      letterSpacing: {
        // Uppercase kicker tracking
        "kicker":      "0.10em",
        "kicker-tight":"0.07em",
        "kicker-wide": "0.13em",
        "kicker-xl":   "0.16em",
        // Negative tracking for headlines and display numerals
        "tight-1":     "-0.015em",
        "tight-2":     "-0.025em",
        "tight-3":     "-0.04em",
        "display":     "-0.04em",
        "display-lg":  "-0.06em",
      },

      boxShadow: {
        "btn":          "0 12px 24px rgba(27,30,34,0.18)",
        "hero":         "0 14px 28px rgba(27,30,34,0.20)",
        "steel-card":   "0 20px 36px rgba(43,77,99,0.22), 0 1px 0 rgba(255,255,255,0.04) inset",
        "on-steel-btn": "0 6px 14px rgba(0,0,0,0.18)",
        "good-glow":    "0 0 16px rgba(94,143,102,0.55)",
        "bad-glow":     "0 0 16px rgba(182,84,71,0.55)",
        "good-halo":    "0 0 0 4px rgba(94,143,102,0.16)",
        "brass-halo":   "0 0 0 4px rgba(166,130,44,0.16)",
        "photo-edge":   "inset 0 0 0 1px rgba(27,30,34,0.06)",
        "thumb":        "0 1px 3px rgba(0,0,0,0.18)",
      },

      backgroundImage: {
        "steel-card": "linear-gradient(170deg, #2B4D63 0%, #1F3B4F 100%)",
        // Diagonal-stripe placeholder for knife photos
        "stripes":    "repeating-linear-gradient(135deg, rgba(27,30,34,0.05) 0 6px, rgba(27,30,34,0.00) 6px 14px)",
      },

      backdropBlur: {
        "tab": "14px",
      },
    },
  },
};

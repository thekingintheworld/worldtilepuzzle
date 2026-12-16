---
name: "Khmer Word Mahjong"
description: "Warm, culturally grounded Khmer-inspired design system for a Mahjong-solitaire word-learning game."
---

## Overview

Khmer Word Mahjong (`ល្បែងផ្គុំពាក្យខ្មែរ`) pairs tactile ivory Mahjong tiles with warm Angkor-inspired heritage tones. Designed for pupils, students, and Khmer learners aged 10 and up, the system prioritizes effortless legibility of stacked Khmer consonants, subscripts, and vowel endings over ornate clutter.

The aesthetic blends **Tactile Skeuomorphism** for interactive game tiles (soft 3D bevels, warm ivory surfaces, subtle temple-gold rims) with **Warm Minimalist** clarity for HUD controls, navigation, and learning cards. Subtle *kbach* traditional ornament frames and faint Angkor silhouettes anchor the cultural identity without ever competing with Khmer script.

## Colors

The palette is anchored in deep Angkor red (`#8B1E1E`) and temple gold (`#C9A227`) resting on a warm cream-parchment ground (`#F8F1E3`) with rich dark brown ink (`#3B2A1A`). Semantic feedback uses jade green (`#2E7D5B`) for valid word matches and soft red (`#C0392B`) for mismatches, while locked or disabled states step down to muted warm grey (`#9E9488`).

- **Primary (`primary`):** Deep Angkor red `#8B1E1E` for primary actions, active navigation, and brand anchors, paired with cream `#F8F1E3` text.
- **Accent (`accent`):** Temple gold `#C9A227` for stars, selection glows, combo highlights, and tile rims.
- **Surfaces (`surface` / `surface-container-*`):** Cream parchment `#F8F1E3` as the main canvas, stepping to bright ivory `#FFFDF8` for open Mahjong tiles and elevated cards.
- **Special Tile Tones:** Warm gold `#FFEFCE` for double-point Gold tiles, frosted sky `#E3F3FF` for Ice tiles, and muted stone `#DDD5C7` for locked tiles.

```yaml
colors:
  primary: "#8B1E1E"
  on-primary: "#F8F1E3"
  primary-container: "#FFDAD6"
  on-primary-container: "#410003"
  accent: "#C9A227"
  on-accent: "#241A00"
  gold-surface: "#FFEFCE"
  on-gold-surface: "#3D2E00"
  surface: "#F8F1E3"
  on-surface: "#3B2A1A"
  surface-container-lowest: "#FFFDF8"
  surface-container-low: "#F3E9D6"
  surface-container: "#EDE0C8"
  surface-container-high: "#E4D3B5"
  on-surface-variant: "#705A47"
  outline: "#9E9488"
  outline-variant: "#D4C5AE"
  success: "#2E7D5B"
  on-success: "#FFFFFF"
  success-container: "#BEFFDB"
  on-success-container: "#002113"
  error: "#C0392B"
  on-error: "#FFFFFF"
  error-container: "#FFEDEA"
  on-error-container: "#410000"
  ice-surface: "#E3F3FF"
  on-ice-surface: "#003549"
  ice-border: "#7AB2D2"
  locked-surface: "#DDD5C7"
  on-locked-surface: "#5C5349"
```

## Typography

**Kantumruy Pro** is used across all headline, body, label, and tile roles so Khmer and Latin characters share a unified, modern geometric rhythm. Khmer text is sized generously with comfortable line-height so stacked subscript consonants (`ស្អ`, `ប្រ`, `ផ្លែ`) and dotted-circle vowel endings (`◌ាប់`) remain crisp and unmistakable on a 360px–390px mobile screen.

```yaml
typography:
  display-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.25px
  display-lg-mobile:
    fontFamily: "Kantumruy Pro"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.2px
  headline-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: 0px
  headline-md:
    fontFamily: "Kantumruy Pro"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-md:
    fontFamily: "Kantumruy Pro"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  tile-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: 0px
  body-md:
    fontFamily: "Kantumruy Pro"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 21px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Kantumruy Pro"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Kantumruy Pro"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
```

## Layout & Spacing

Mobile screens use a fluid single-column layout (`360px–390px` viewport) with `16px` horizontal page padding and a strict `4px` / `8px` spacing grid. The gameplay board reserves the central vertical zone for stacked Mahjong tiles with generous tap targets (`>= 48px` tile width/height) and keeps top HUD metrics and bottom power-up controls anchored cleanly at the edges.

```yaml
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  2xl: 32px
```

## Elevation & Depth

Depth is expressed through tactile tile layering and warm, low-opacity brown shadows (`rgba(59, 42, 26, 0.16)`) rather than cool grey drop shadows. Open Mahjong tiles carry a crisp `1.5px` temple-gold border and a `4px` solid ivory-tan bottom bevel to evoke physical stacked tiles; selected tiles lift upward with a bright gold ring. Locked tiles sit recessed with muted stone fill and no glow.

## Shapes

UI containers use friendly, rounded corners: `12px` (`md`) for Mahjong tiles and standard cards, `16px` (`lg`) for primary action sheets and featured cards, and `9999px` (`full`) for pills, combo badges, and primary/secondary buttons.

```yaml
rounded:
  sm: 6px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions feel crisp and tactile. Tile selection lifts in `120ms` with an ease-out curve; matched pairs fade and scale down smoothly; feedback cards slide up from the bottom edge in `220ms`.

```yaml
motion:
  tile-select:
    duration: 120ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  card-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

Copy is warm, encouraging, and clear for learners aged 10+. English serves as the primary UI language, paired with Khmer script wherever words, tiles, or cultural titles appear. Button labels use direct action verbs (*Log in*, *Play*, *Shuffle*, *Next Level*). Error and feedback messages stay constructive and concise, explaining what happened and what to do next.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`

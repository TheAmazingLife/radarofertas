---
name: Urban Alert Minimalist
colors:
  surface: '#fcf9f8'
  surface-dim: '#dcd9d9'
  surface-bright: '#fcf9f8'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f3f2'
  surface-container: '#f0eded'
  surface-container-high: '#eae7e7'
  surface-container-highest: '#e5e2e1'
  on-surface: '#1c1b1b'
  on-surface-variant: '#5b403b'
  inverse-surface: '#313030'
  inverse-on-surface: '#f3f0ef'
  outline: '#8f706a'
  outline-variant: '#e3beb7'
  surface-tint: '#b5260b'
  primary: '#b12408'
  on-primary: '#ffffff'
  primary-container: '#d53d21'
  on-primary-container: '#fffbff'
  inverse-primary: '#ffb4a5'
  secondary: '#006c49'
  on-secondary: '#ffffff'
  secondary-container: '#6cf8bb'
  on-secondary-container: '#00714d'
  tertiary: '#825100'
  on-tertiary: '#ffffff'
  tertiary-container: '#a36700'
  on-tertiary-container: '#fffbff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdad3'
  primary-fixed-dim: '#ffb4a5'
  on-primary-fixed: '#3e0400'
  on-primary-fixed-variant: '#8e1500'
  secondary-fixed: '#6ffbbe'
  secondary-fixed-dim: '#4edea3'
  on-secondary-fixed: '#002113'
  on-secondary-fixed-variant: '#005236'
  tertiary-fixed: '#ffddb8'
  tertiary-fixed-dim: '#ffb95f'
  on-tertiary-fixed: '#2a1700'
  on-tertiary-fixed-variant: '#653e00'
  background: '#fcf9f8'
  on-background: '#1c1b1b'
  surface-variant: '#e5e2e1'
typography:
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '800'
    lineHeight: 38px
    letterSpacing: -0.03em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 26px
    fontWeight: '800'
    lineHeight: 32px
    letterSpacing: -0.025em
  headline-md:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '700'
    lineHeight: 28px
    letterSpacing: -0.02em
  headline-sm:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '700'
    lineHeight: 24px
    letterSpacing: -0.015em
  title-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
    letterSpacing: -0.01em
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 18px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Inter
    fontSize: 10px
    fontWeight: '700'
    lineHeight: 12px
    letterSpacing: 0.04em
  display-price:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '800'
    lineHeight: 26px
    letterSpacing: -0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-sm: 0.75rem
  margin: 1rem
  margin-tablet: 1.5rem
  margin-desktop: 2rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

The design system establishes a high-utility, hyper-local, community-driven interface engineered for rapid street-level interactions. Tailored for one-handed mobile navigation in bright outdoor conditions, the visual tone balances direct utilitarian clarity with warm, alert responsiveness. 

### Core Aesthetic Pillars
- **Radical Utilitarianism:** Visual decorations are stripped down in favor of data hierarchy: distance, temporal validity, price differential, and social consensus take absolute priority.
- **Street-Optimized Ergonomics:** Critical controls occupy the natural bottom thumb-arc (48px minimum target sizes), leaving viewing areas unobstructed.
- **Anonymous Community Warmth:** Vibrant accents signal opportunity and urgency without bureaucratic friction or user profiling clutter.

## Colors

The palette balances clean functional neutrality with high-signal accent tones to facilitate micro-reading in outdoor and bright ambient environments.

### Color Roles & Guidelines
- **Canvas & Backgrounds:** Crisp base white (`#FFFFFF`) layered over structured tint tones (`#F8F9FA` canvas background, `#F1F3F5` divider wells) creates distinct spatial zones without heavy ink.
- **Surfaces & Borders:** Containers use pure white surfaces bound by a crisp hairline border (`#E5E7EB`) to define boundaries against low-luminance ambient sunlight.
- **Primary Accent (`#F95738`):** Represents alertness, discounts, call-to-actions, and main interactive highlights. High-visibility orange with an assertive, friendly punch.
- **Community Validation (`#10B981`):** Applied exclusively to positive community status, live verifications ("¡Sigue ahí!"), and authentic upvotes.
- **Time Decay & Urgency (`#F59E0B`):** Warns of expiring deals, short-duration alerts, and fleeting neighborhood opportunities.
- **Text & Hierarchy:** Extreme legibility is driven by `#1A1A1A` for headers and dominant prices, paired with slate `#64748B` for meta data (timestamps, distances, anonymous signatures).

## Typography

Inter serves as the sole typographic engine, deployed for its technical neutrality, large x-height, and open aperture design which resists degradation on mobile screens outdoors.

### Typographic Hierarchy & Layout Rules
- **Numerical Dominance:** Prices, discounts, and expiration times use heavier weights (`700` and `800`) with tight tracking (`-0.03em`) to enable fast recognition while walking.
- **Metadata Clarity:** Secondary metrics (distance in meters, timestamps) are set strictly in `label-md` or `body-sm` using tabular figures to ensure numbers align neatly across dynamic deal streams.
- **Caps & Case:** Uppercase treatment is reserved exclusively for micro-status tags (`label-sm`), such as flash tags and urgency indicators.

## Layout & Spacing

The structural layout uses a mobile-first fluid model prioritizing the bottom 60% of the screen (the "Thumb Zone") for primary gestures, quick filters, and verification actions.

### Responsive Breakpoints & Mechanics
- **Mobile (< 640px):** Single-column stream. Edge margins are fixed at `1rem` (16px) to maximize horizontal real estate. Bottom sheet overlays and floating action triggers live within the lower 80px boundary.
- **Tablet (640px - 1024px):** 2-column masonry or fluid grid with `1.5rem` outer margins. Filter controls migrate from bottom sheets to an anchor bar.
- **Desktop (> 1024px):** Max container width locked at `720px` centered for feed-focused utility, or an asymmetrical split view with map anchoring on the left and stream scrolling on the right. Outer margins expand to `2rem`.
- **Rhythm & Touch Buffers:** Spacing tokens govern strict touch-target buffers: all interactive buttons enforce a minimum 48px hit dimension regardless of internal label size.

## Elevation & Depth

Visual separation relies on clean surface layering paired with ultra-subtle ambient shadows and low-contrast borders rather than heavy drop shadows.

### Elevation Hierarchy
- **Level 0 (Canvas Base):** Background canvas rendered in `#F8F9FA`. Inset containers use `#F1F3F5`.
- **Level 1 (Deal Cards & Standard Surfaces):** White background (`#FFFFFF`), encased in a crisp hairline border (`1px solid #E5E7EB`), accompanied by an ultra-diffused ambient shadow: `box-shadow: 0 1px 3px 0 rgba(0, 0, 0, 0.04), 0 1px 2px -1px rgba(0, 0, 0, 0.02)`.
- **Level 2 (Active/Pressed Cards & Dynamic Menus):** Elevated card state upon hover or active touch: `box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.06), 0 2px 4px -2px rgba(0, 0, 0, 0.04)`. Border remains `#E5E7EB`.
- **Level 3 (Sticky Bottom Bars & Action Triggers):** Raised bottom navigation, floating capture button, and snackbars: `box-shadow: 0 -4px 12px 0 rgba(0, 0, 0, 0.05)`.
- **Level 4 (Modals & Sheet Overlays):** Bottom sheets and full-screen prompt dialogues: `box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.08), 0 8px 10px -6px rgba(0, 0, 0, 0.04)`.

## Shapes

The design system applies a disciplined dual-radius strategy that balances organic accessibility with structural density.

### Shape Assignment Rules
- **Container Surfaces (`rounded-lg` / 16px):** Used on deal cards, bottom sheets, full-width inputs, and dialogue modules to soften touchpoints.
- **Interactive Micro-Components (Full Pill):** Badges, verification counters, status tags, and quick-filter chips utilize fully rounded ends (`border-radius: 9999px`) to emphasize tap accessibility and contrast against square content media.
- **Embedded Media:** Image previews within deal cards inherit a matching internal corner radius of 12px (`rounded-md` equivalent) to maintain concentric border spacing with card shells.

## Components

### Buttons & Touch Targets
- **Primary Action (Report Deal / Confirm):** Height: 48px minimum. Solid `#F95738` background, `#FFFFFF` text, `title-md` font. Border-radius: 12px. Pressed state dims to `#E04627`.
- **Community Affirmation Button ("¡Sigue ahí!"):** Height: 48px. Surface `#FFFFFF`, border `1.5px solid #10B981`, text `#10B981`. Active state shifts to solid `#10B981` with white text.
- **Icon / Secondary Utility:** Height: 48px, width: 48px. Surface `#F1F3F5`, icon `#1A1A1A`.

### Cards (Offer Module)
- **Structure:** Encased in `#FFFFFF` with 16px corner radii and `1px solid #E5E7EB`.
- **Header:** Top row flex layout displaying location radius (e.g., "A 250m") and dynamic expiration badge (e.g., "Expira en 2h" with amber background tint `#FEF3C7` and text `#B45309`).
- **Body:** Bold offer title (`title-md`, `#1A1A1A`), accompanied by striking discounted price (`display-price`, `#F95738`) alongside strikethrough original price (`body-sm`, `#64748B`).
- **Footer:** Anonymous verification bar with upvote/validation count, reporter alias (e.g., "Vecino anónimo"), and one-tap confirmation action.

### Filter Chips
- **Geometry:** Height: 36px. Full pill radius (`9999px`). Horizontal auto-scrolling rail.
- **Default State:** `#FFFFFF` fill, `#E5E7EB` border, text `#64748B` (`label-md`).
- **Selected State:** `#1A1A1A` fill, `#1A1A1A` border, text `#FFFFFF`.

### Input Fields (Quick-Post)
- **Geometry:** Height: 52px for outdoor touch accuracy. Radius: 12px. Background: `#FFFFFF`. Hairline border: `#E5E7EB`.
- **Focus State:** Border transitions to 2px solid `#F95738` with zero outer shadow blur.
- **Helper Labels:** High-contrast placeholder text `#94A3B8`.

### Checkboxes & Segmented Controls
- **Toggle Elements:** Large 24px base footprint with an enlarged 48px invisible tap target overlay. Check fills with `#F95738` upon selection.
- **Quick-Expiry Radios:** Horizontal segmented tiles (1h, 3h, Hoy) styled as flat segmented pills inside a `#F1F3F5` container well.
---
name: "Blood Donor Finder — Nepal"
description: "A calm, warm, trustworthy bilingual (English & Nepali) mobile design system for urgent blood donor matching in Nepal."
---

# Blood Donor Finder — Design System

## Overview

Blood Donor Finder connects people in urgent need of blood with compatible nearby donors across Nepal. Because users are often stressed during medical emergencies, the interface prioritizes **calm clarity, human warmth, and speed**—a blood request can be created in under one minute.

The visual language blends **Warm Humanist** minimalism with high-contrast accessibility: warm cream surfaces (`#FFF8F2`), crisp white cards (`#FFFFFF`), a 16px card radius, soft ambient shadows, rounded line icons, and simple warm illustrations (no gore, no close-up needles). Red is reserved strictly for primary actions and genuine urgency, and status is never communicated by color alone—every state pairs hue with an icon and clear bilingual text.

## Colors

The palette anchors on a purposeful crimson primary (`#B3261E` in light mode, `#FF8A75` with dark text in dark mode), paired with warm terracotta (`#C65D3B`), amber (`#E8A33D` with dark text) for caution and eligibility highlights, and cream/espresso neutrals.

- **Primary (`#B3261E` light / `#FF8A75` dark):** Main actions ("Request Blood", "Accept Request") and urgent badges only.
- **Secondary Terracotta (`#C65D3B`):** Warm supportive accents, secondary highlights, and Nepal-inspired earthiness.
- **Accent Amber (`#E8A33D`):** Eligibility countdowns, moderate urgency, and warm highlights—always paired with dark text (`#2B1B17`).
- **Success (`#2E7D4F`) & Error (`#C62828`):** Donation completed, verified donor, and form/network errors.
- **Privacy & Restraint:** Never use red decoratively. Never display phone numbers or exact donor coordinates before a donor accepts.

```yaml
colors:
  terracotta: "#C65D3B"
  amber: "#E8A33D"
  on-amber: "#2B1B17"
  success: "#2E7D4F"
  on-success: "#FFFFFF"
  error: "#C62828"
  on-error: "#FFFFFF"
  light:
    primary: "#B3261E"
    on-primary: "#FFFFFF"
    primary-container: "#FFEDEA"
    on-primary-container: "#690003"
    secondary: "#9F4021"
    on-secondary: "#FFFFFF"
    secondary-container: "#FFDBD0"
    on-secondary-container: "#5E1700"
    accent: "#E8A33D"
    on-accent: "#2B1B17"
    accent-container: "#FFEEDD"
    on-accent-container: "#462B00"
    background: "#FFF8F2"
    on-background: "#2B1B17"
    surface: "#FFFFFF"
    on-surface: "#2B1B17"
    surface-container-low: "#FFF3EA"
    surface-container: "#FBECE2"
    surface-container-high: "#F5E2D6"
    muted: "#7A625A"
    outline: "#A79089"
    outline-variant: "#F0DBD3"
    success-container: "#E3F5EA"
    on-success-container: "#00391D"
    error-container: "#FFDAD6"
    on-error-container: "#690007"
  dark:
    primary: "#FF8A75"
    on-primary: "#2B1B17"
    primary-container: "#690003"
    on-primary-container: "#FFDAD5"
    secondary: "#FF8B66"
    on-secondary: "#3A0B00"
    secondary-container: "#5E1700"
    on-secondary-container: "#FFDBD0"
    accent: "#FFB956"
    on-accent: "#2A1800"
    accent-container: "#462B00"
    on-accent-container: "#FFDDB5"
    background: "#1A1210"
    on-background: "#F7EDE8"
    surface: "#261B18"
    on-surface: "#F7EDE8"
    surface-container-low: "#211714"
    surface-container: "#30231F"
    surface-container-high: "#3B2B26"
    muted: "#C2A59C"
    outline: "#76645F"
    outline-variant: "#3F2C25"
    success-container: "#00391D"
    on-success-container: "#A4F4BC"
    error-container: "#690007"
    on-error-container: "#FFDAD6"
```

## Typography

A trilingual-ready type system using **Poppins** for English headings, **Inter** for clean UI body copy and numerals, and **Noto Sans Devanagari** for full Nepali (नेपाली) script support. All numeric metrics, countdowns, and phone numbers use `tabular-nums`.

```yaml
typography:
  display-lg:
    fontFamily: "Poppins"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Poppins"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Poppins"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 32px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Poppins"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: -0.1px
  title-lg:
    fontFamily: "Poppins"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  nepali-headline:
    fontFamily: "Noto Sans Devanagari"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 32px
    letterSpacing: 0px
  nepali-body:
    fontFamily: "Noto Sans Devanagari"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first **390×844** base viewport on an **8pt spacing grid** (4px half-step for tight icon/label gaps). Standard page horizontal padding is `16px` (`gutter-md`), with `16px`–`24px` vertical breathing room between sections. Every interactive touch target is at least `48px × 48px` (`min-h-[48px]`). Layouts use flexible wrapping and `min-h-*` containers so text survives 200% font scaling without clipping.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 40px
  page-margin: 16px
```

## Elevation & Depth

Cards sit on `#FFFFFF` (light) or `#261B18` (dark) with a subtle `1px` warm outline (`outline-variant`) and soft diffused ambient shadow (`0 4px 16px rgba(43, 27, 23, 0.06)` in light mode; tonal surface elevation in dark mode). Avoid heavy drop shadows or glassmorphism blur.

## Shapes

Generous, friendly corners: **16px** (`rounded-lg`) for primary cards, **12px** (`rounded-md`) for inputs and buttons, **24px** (`rounded-xl`) for bottom sheets and dialogs, and `rounded-full` for blood group pills, status chips, and avatars.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Calm, reassuring transitions without jitter or decorative loops. Interactive taps respond in `120ms`, while bottom sheets and dialogs enter smoothly over `240ms` with decelerating easing. Respect `prefers-reduced-motion`.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 160ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone:** Calm, respectful, encouraging, and direct. Avoid alarmist jargon or guilt-tripping.
- **Bilingual Parity:** Every key label, button, and emergency prompt has natural English and Nepali (`नेपाली`) copy.
- **Action Labels:** Use clear verb phrases naming the outcome: *"Request Blood"*, *"Accept Request"*, *"Mark as Donated"*, *"Verify Donor"*.
- **States:** Every data screen provides a calm loading skeleton, a helpful empty state with a next step, a clear error state with a retry action, an offline notice, and a reassuring success confirmation.
- **Do's and Don'ts:**
  - **Do** pair every status color with an icon and text label.
  - **Do** keep touch targets >= 48px height.
  - **Don't** show phone numbers or exact donor GPS locations before a donor accepts.
  - **Don't** use gore, syringes, or close-up needles in any illustration or icon.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Modal** → `@components/modal.html` — `modal-standard`, `modal-alert`, `modal-drawer`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`


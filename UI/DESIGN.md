---
name: CareNova
colors:
  surface: '#fbf9f6'
  surface-dim: '#dbdad7'
  surface-bright: '#fbf9f6'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3f0'
  surface-container: '#efeeeb'
  surface-container-high: '#eae8e5'
  surface-container-highest: '#e4e2df'
  on-surface: '#1b1c1a'
  on-surface-variant: '#44474c'
  inverse-surface: '#30312f'
  inverse-on-surface: '#f2f0ed'
  outline: '#74777d'
  outline-variant: '#c4c6cd'
  surface-tint: '#4f6073'
  primary: '#041627'
  on-primary: '#ffffff'
  primary-container: '#1a2b3c'
  on-primary-container: '#8192a7'
  inverse-primary: '#b7c8de'
  secondary: '#346665'
  on-secondary: '#ffffff'
  secondary-container: '#b5eae7'
  on-secondary-container: '#386b69'
  tertiary: '#131522'
  on-tertiary: '#ffffff'
  tertiary-container: '#272938'
  on-tertiary-container: '#8f90a2'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d2e4fb'
  primary-fixed-dim: '#b7c8de'
  on-primary-fixed: '#0b1d2d'
  on-primary-fixed-variant: '#38485a'
  secondary-fixed: '#b8ecea'
  secondary-fixed-dim: '#9cd0cd'
  on-secondary-fixed: '#00201f'
  on-secondary-fixed-variant: '#194e4d'
  tertiary-fixed: '#e1e1f5'
  tertiary-fixed-dim: '#c5c5d8'
  on-tertiary-fixed: '#191b29'
  on-tertiary-fixed-variant: '#444655'
  background: '#fbf9f6'
  on-background: '#1b1c1a'
  surface-variant: '#e4e2df'
typography:
  display-lg:
    fontFamily: Public Sans
    fontSize: 40px
    fontWeight: '600'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Public Sans
    fontSize: 30px
    fontWeight: '600'
    lineHeight: 38px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Public Sans
    fontSize: 26px
    fontWeight: '600'
    lineHeight: 32px
  headline-md:
    fontFamily: Public Sans
    fontSize: 24px
    fontWeight: '500'
    lineHeight: 32px
  body-lg:
    fontFamily: Public Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Public Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Public Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.05em
  label-sm:
    fontFamily: Public Sans
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 8px
  xs: 4px
  sm: 12px
  md: 24px
  lg: 40px
  xl: 64px
  margin-mobile: 20px
  gutter-mobile: 16px
---

## Brand & Style
The design system for this high-end medical appointment platform is built on the pillars of **intelligence, serenity, and precision**. It aims to transform the often-anxious experience of medical booking into a journey of calm and curated care.

The visual style is **Elevated Minimalism** with a **Glassmorphic** layer. It prioritizes clarity and high-end editorial aesthetics over standard utility. The interface utilizes generous whitespace and asymmetric layouts to move away from "app-like" repetitiveness toward a digital concierge experience. Every interaction should feel intentional, quiet, and premium, evoking the atmosphere of a private, boutique medical practice.

## Colors
The palette is rooted in an organic, warm-white base to avoid the sterile feeling of pure white. 

- **Primary (Midnight Navy):** Reserved for high-contrast typography and critical action states. It provides the "intellectual" weight of the brand.
- **Secondary (Muted Teal/Sage):** Used for interactive elements, success states, and subtle branding accents. It provides a calming, "caring" touch.
- **Tertiary (Subtle Lavender):** A unique highlight color used for specialized tags, selected dates, or premium membership indicators to differentiate the experience.
- **Surfaces:** A combination of Ivory (#FCFAF7) for the main background and Light Gray-Blue (#F0F4F8) for secondary structural regions to create soft, tonal depth.

## Typography
This design system utilizes **Public Sans** for its institutional clarity and clean, modern proportions. 

The hierarchy is editorial in nature. Large display headings use tighter letter-spacing and semi-bold weights to command attention, while body text remains neutral and highly legible with open line-heights. Labels use uppercase styling and increased tracking to create a sense of organized, professional categorization. On mobile, headlines scale down slightly to maintain a high "ink-to-white-space" ratio, ensuring the interface never feels crowded.

## Layout & Spacing
The layout follows a **fluid grid** model with a heavy emphasis on asymmetric balance. 

- **Mobile:** A 4-column grid with 20px outside margins. 
- **Rhythm:** Spacing is used to group related medical information without the need for heavy borders. We use "LG" (40px) and "XL" (64px) spacing between major sections to allow the content to breathe, emphasizing the "Calm" brand pillar.
- **Asymmetry:** Content density should vary; for example, a doctor's bio might be left-aligned with a large right-side margin, while appointment times are arranged in a dense, justified cluster below it.

## Elevation & Depth
Depth is achieved through **Glassmorphism** and **Tonal Layering** rather than traditional drop shadows.

- **The Glass Layer:** Floating headers, bottom navigation bars, and modal overlays use a high-refraction backdrop blur (20px+) with a 70% opaque Ivory background. 
- **Tonal Tiers:** The primary surface is Ivory. Content sections sit on Gray-Blue (#F0F4F8) "islands" with no borders.
- **Subtle Ambient Shadows:** Where elevation is necessary (e.g., a primary action button), use an ultra-diffused shadow tinted with the Midnight Navy color at 5% opacity. This prevents the "muddy" look of gray shadows and maintains a premium feel.

## Shapes
The shape language is **Rounded**, favoring organic and approachable forms.

Standard interactive elements like buttons and input fields use a 0.5rem (8px) radius. Larger surface areas—such as doctor profile summaries or health charts—utilize the `rounded-xl` (1.5rem/24px) setting to create a soft, protective feel. This avoids the sharpness of "technical" apps while maintaining more structure than a "playful" pill-shaped system.

## Components
Consistent component styling ensures the interface feels like a singular, premium ecosystem:

- **Primary Buttons:** Features a subtle linear gradient from the Muted Teal to a slightly darker shade. Typography is center-aligned White or Ivory.
- **Segmented Controls:** These should be styled as "Tonal" switches—a Gray-Blue track with an Ivory "sliding" indicator that has a micro-shadow.
- **Input Fields:** Use a "minimalist floating" style. No bottom border; instead, a solid Gray-Blue background with 8px rounding. Upon focus, the background transitions to a very faint Lavender tint.
- **Chips/Tags:** Used for medical specialties or available times. These should be "Ghost" style (border only) or solid Lavender with Navy text for "Selected" states.
- **Progress Indicators:** Use thin, 2px lines rather than thick bars to maintain the "high-end" aesthetic.
- **Iconography:** Use light-weight (2pt) monoline icons with rounded caps, colored in Muted Teal to provide visual cues without overwhelming the text.
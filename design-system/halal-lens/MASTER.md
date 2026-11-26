# Halal Lens design system

Visual source of truth for the Flutter app, derived from the approved Unlabed
food-scanner reference while retaining Halal Lens's evidence and trust needs.

## Direction

Editorial food utility: bold, product-led, and energetic without looking like a
template. The experience should feel photographed and art-directed, not filled
with generic gradients, illustrations, or equal-weight cards.

## Principles

- Lead with one oversized message, product image, or camera action.
- Use strong contrast and generous negative space to establish hierarchy.
- Reserve citron for primary actions and active scanner states.
- Use lavender for personalized or explanatory guidance.
- Use onyx for decisive information panels and high-contrast controls.
- Repeat the barcode motif as a recognizable brand asset.
- Keep evidence complete, but place it after the immediate product decision.
- Keep the product architecture to Home, History, Favorites, and Settings.
- Never show community feeds, internal rule metadata, or foreign-language raw
  fields when they do not help the current scan decision.

## Color

| Role | Value | Usage |
|---|---|---|
| Onyx | `#101010` | Headline panels, text, scan control |
| Pure white | `#FFFFFF` | Cards, inputs, product photography surfaces |
| Porcelain | `#F6F6F6` | Main light canvas |
| Citron | `#DFF56A` | Primary actions, active mode, brand moments |
| Lavender | `#DCD6F7` | Personalized guidance |
| Halal green | `#167455` | Positive status only |
| Review amber | `#9A681D` | Caution status only |
| Harm red | `#A83A32` | Negative status only |

Status colors always include an icon and text label. Citron is not a substitute
for halal status green.

## Typography

Use Geist throughout.

- Hero: 40–48sp, bold, tight tracking, short line length.
- Page/product title: 28–32sp, bold.
- Section title: 18–22sp, semibold.
- Body: 15–16sp, regular, 1.4–1.5 line height.
- Eyebrow/meta: 11–13sp, medium or semibold, modest tracking.

Avoid excessive all-caps; reserve it for short eyebrows and small labels.

## Geometry and spacing

- Spacing scale: 4, 8, 12, 16, 24, 32, 48.
- Phone gutter: 24px.
- Core radii: 10px controls, 16px feature cards.
- Controls: at least 44dp, primary actions 56dp.
- Product images use white, uncluttered surfaces and `BoxFit.contain`.
- Persistent shadows are subtle and limited to search/input elevation.

## Signature components

- Home hero: oversized “What’s inside?” headline and citron barcode scan card.
- Barcode motif: deterministic black bars; never use a generic AI illustration.
- Product card: image-first, concise identity, small status marker.
- Result hero: large contained product image followed by product identity.
- Decision panel: onyx surface with white type and semantic status icon.
- Guidance panel: lavender surface, plain-language recommendation.
- Scanner mode switch: white tray, citron active tab, Barcode/Ingredients labels.
- Scanner secondary actions: explicit onyx/white contrast; never depend on
  inherited text-button colors over camera content.
- Primary CTA: citron fill, onyx label, 10px radius, optional northeast arrow.
- Bottom navigation: quiet white surface with four evenly spaced destinations;
  scanning starts from the dominant Home card and never overlaps navigation.

## Motion

Use 120–180ms touch feedback and 200–300ms screen transitions. Camera lock can
use one haptic. Respect reduced-motion preferences and never animate decoration
continuously.

## Forbidden patterns

- Gradients, glassmorphism, glows, floating decorative blobs.
- Repeating identical rounded cards for every content block.
- Emoji or generated illustrations as core interface elements.
- Generic feature-tile marketing layouts inside the product.
- Excessive pills, centered copy, or verbose labels.
- Color-only status communication.

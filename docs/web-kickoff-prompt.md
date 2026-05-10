We're extending the Sharpening Sherpa design system to a marketing
website. The mobile design system, prototype, and handoff package
already exist in design/. This new web work lives in a new design/web/
folder and reuses the same tokens, voice, and brand personality — but
adapts component vocabulary for desktop web.

## Context

Sharpening Sherpa is a knife sharpening trainer: a small Bluetooth
device that magnetically attaches to a kitchen knife and provides
real-time visual and haptic feedback to help users maintain a
consistent bevel angle while sharpening on a whetstone. The mobile
companion app handles configuration, knife profiles, session tracking,
and real-time visualization.

The website is the public-facing product site — for people discovering
the product, learning what it does, and signing up for pre-order /
launch notifications. Hardware is in development; the site is
pre-launch marketing.

## Read first

Before generating, read these files to ground in the existing system:
- design/tokens.css and design/tailwind.config.js — token foundation
- design/components.md — mobile component inventory (for vocabulary reference)
- design/translation-notes.md — design language and intent
- design/design-system.html — visual reference for the system

Match the tone, color palette, typography, and overall personality.
Do not reinvent the brand.

## Brand personality (for reference)

Quiet, considered, craft-tool. Mentor energy — the product is a guide
through skill development, not a gadget. Lean into the Sharpening
Sherpa name (a guide through difficult terrain) and the broader
context of Japanese knife culture and whetstone tradition.

Visual reference brands: Hasselblad, Leica, Filson, Best Made Co.,
Field Notes, Alessi — well-crafted physical products with thoughtful
web presences. Avoid: tech-gadget aesthetic, gamified/playful tone,
Silicon Valley startup tropes (no "Revolutionary AI-powered…").

## Deliverable structure
design/web/
tailwind.config.js          # extends mobile config; web-specific additions
ui-web.jsx                  # shared web components
index.html                  # nav hub linking to every page
pages/
01-homepage.html
02-device.html
03-app.html
04-how-it-works.html
05-faq.html
06-preorder.html

Same CDN pattern as the mobile prototype: Tailwind CDN, React via CDN,
Babel-in-browser. Each page references the shared tailwind.config.js
and ui-web.jsx via script tags.

## Pages — content briefs

### 01 Homepage
Hero with product imagery placeholder (knife + stone + device, or a
representative product shot), one-line value proposition, primary CTA
("Notify me at launch" or similar). Below the fold: short feature grid
(3–4 features), a "how it works" preview strip, testimonial / social
proof placeholder, secondary signup CTA. Standard footer.

### 02 Device
The hardware itself. Hero shot, what it is in 1–2 paragraphs, key
features (magnetic mount, IMU-based angle sensing, haptic + LED
feedback, BLE connectivity), specifications panel (size, weight,
battery life, compatibility — use realistic placeholder values),
what's in the box.

### 03 App
The companion app. Phone-frame mockups showing simplified versions of
the existing mobile prototype screens — pick 3 representative ones
(probably Home, Live sharpening, Session summary). Features list
(knife profiles, real-time feedback, session history, trends over
time). "Available on iOS and Android" with badge placeholders. The
Live sharpening view is the most visually distinctive element of
the entire product — give it prominent treatment.

### 04 How it works
Visual step-by-step: (1) Mount the device on your knife. (2) Calibrate
on the stone. (3) Sharpen with real-time feedback. (4) Review your
session and improve over time. Each step gets an illustration
placeholder, a heading, and a short paragraph.

### 05 FAQ
8–10 realistic questions in the brand voice. Suggested topics:
compatibility (which knives, ceramic, single-bevel), accuracy claims,
learning curve, battery life, water resistance, app requirements,
pricing, shipping timeline.

### 06 Pre-order
Email signup for launch notifications. Brief value-prop recap.
Realistic placeholder pricing clearly marked as placeholder
(e.g., "Early bird: $199 — Standard: $249 (placeholder pricing)").
Form with email field. No real form handler — visual only.

## Constraints

- **Use existing tokens.** Don't invent new ones unless you genuinely
  cannot express something with what's in tokens.css. If you must add
  any, document them with a comment in tailwind.config.js explaining
  why. Likely candidates: web-specific spacing (large hero padding,
  section gaps) and possibly larger type-scale steps.
- **No arbitrary-value Tailwind classes** (bg-[#xxx], text-[24px],
  etc.). Same rule as the mobile conversion. Every value resolves to
  a named token.
- **Desktop-first design** at ~1440px primary composition viewport.
  Apply responsive breakpoints (sm/md/lg) where straightforward, but
  don't over-invest in mobile responsive — this is a review deck, not
  production code.
- **Realistic placeholder copy in the brand voice.** No lorem ipsum.
  Write plausible product copy that fits the personality.
- **Realistic placeholder imagery.** Solid-color blocks, simple SVG
  illustrations, or labeled image-region rectangles sized to indicate
  intended content. Do not try to embed real photos.
- **No JavaScript interactivity** beyond what's needed to render. This
  is a static visual deck, not a working site. Forms don't submit,
  carousels don't auto-advance.
- **No build step.** CDN React + Babel-in-browser, same pattern as the
  mobile prototype.

## Before generating

Confirm back to me:
1. The page list above is complete and right (or propose changes)
2. Whether you'll add any web-specific tokens, and what
3. The shared component inventory you plan to build in ui-web.jsx
   (likely candidates: SiteHeader, SiteFooter, Hero, FeatureGrid,
   FeatureCard, CTABlock, FAQItem, PricingCard, PhoneFrame, etc.)

Once I confirm, proceed.
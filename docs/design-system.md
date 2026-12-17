# MintVolt Wallet — Design System (Pixel-Perfect)

| Field | Value |
|---|---|
| Version | 1.0 |
| Date | 2026-12-16 |
| Status | Source of truth for UI implementation |
| Reference | `design-refference/wallet_mintvolt_screens (2).html` |
| Scope | Flutter mobile wallet (Android/iOS), PKR, simulated environment |
| Rule | No app code in this document. Implementation must match these specs 1:1. |

This document defines the **MintVolt** visual system extracted from the reference screens and extended for production. Any deviation requires a design-system update first.

## 1. Design Principles
- **Calm finance:** soft mint canvas, white surfaces, obsidian actions; no noisy gradients except the app background and hero shimmer.
- **One accent:** lime (`#F2FF49`) is the only bright accent. Use it for hero emphasis, success/biometric highlights, and focus moments; never for body text.
- **Obsidian authority:** primary actions and key identity marks use `#121414`.
- **Soft geometry:** large radii (phone 36, sheet 32, hero 24, tile 18, pill 9999).
- **Readable money:** balances/amounts use extra-bold tabular-feeling display, clear PKR formatting, positive/negative color only for deltas.
- **Trust & disclosure:** simulated-environment disclosure is persistent on dashboard and on every receipt/result screen.

## 2. Foundations (Tokens)

### 2.1 Color Tokens
| Token | Hex / Value | Usage | Pixel/contrast note |
|---|---|---|---|
| `bg.canvas` | `#76B8A6` | Outer storyboard/review canvas | Decorative only; not app surface |
| `bg.app.gradient` | `linear-gradient(180deg, #D5F3D7 0%, #E7F9E8 45%, #F2FBF3 100%)` | App screen background | Top-to-bottom, subtle mint |
| `surface.card` | `#FFFFFF` | Cards, sheets, list tiles, nav pill | Primary surface |
| `surface.input` | `#F5F7F6` | Text fields, OTP cells, inactive key surfaces | Neutral input fill |
| `surface.glass` | `rgba(255,255,255,0.90)` | Floating bottom nav | With blur 12px |
| `surface.soft` | `rgba(255,255,255,0.70)` | Small pills on mint bg | Onboarding/sim labels |
| `accent.primary` | `#F2FF49` | Hero card, success ring, biometric, logo dot, scan/accent | Never body text |
| `ink.primary` | `#121414` | Primary text, primary button, icons, active nav | Main contrast |
| `ink.secondary` | `#6B7572` | Secondary text, labels, icons | |
| `ink.tertiary` | `#8A9490` | Hints, placeholders, dividers text | |
| `ink.inverse` | `#FFFFFF` | Text on obsidian | |
| `semantic.positive` | `#16A34A` | Incoming/success amounts, success tags | |
| `semantic.negative` | `#DC2626` | Outgoing/failure/destructive | |
| `semantic.warning` | `#D97706` | Pending/warning (extension) | Used for pending states |
| `tag.euro.bg` / `tag.mint.bg` | `#E8F8EE` | Positive/mint tag bg, mint icon box | |
| `tag.gbp.bg` / `tag.peri.bg` | `#EEF2FF` | Secondary/periwinkle tag bg/icon box | |
| `tag.peri.fg` | `#4F46E5` | Periwinkle icon/text | |
| `icon.teal` | `#2DD4BF` | Teal mark inside obsidian icon box | |
| `divider` | `rgba(18,20,20,0.06)` | List dividers | 1px |
| `divider.strong` | `rgba(18,20,20,0.10)` | Action grid separators | 1px |
| `overlay.scrim` | `rgba(18,20,20,0.32)` | Modal/sheet scrim (extension) | |
| `focus.ring` | `#121414` | Input focus border | 1px/1.5px |
| `shadow.soft.color` | `rgba(18,20,20,0.08)` | Card shadow | |
| `shadow.phone.color` | `rgba(18,20,20,0.22)` | Device frame shadow | Reference only |

### 2.2 Typography
- **Font family:** `Plus Jakarta Sans` (primary), fallback `Inter`, then system sans.
- **Rendering:** antialiased; tabular/lining figures for money where platform supports.
- **Scale:**

| Style | Size / Line / Weight | Tracking | Usage |
|---|---:|---:|---|
| Display / Amount XL | 36/40 / 800 | -0.03em | Hero amount, success amount, PIN/transfer amount |
| Display / Amount L | 34/38 / 800 | -0.03em | Dashboard balance |
| H1 / Screen hero | 24/29 / 800 | -0.03em | Big title (splash/onboarding/result) |
| H2 / Section title | 20/25 / 700 | -0.02em | Screen title, profile name |
| H3 / Card title | 16/21 / 600 | -0.01em | Top bar title |
| Body / Strong | 14/20 / 600 | 0 | List primary, buttons, nav labels |
| Body | 14/20 / 500 | 0 | General body |
| Body / Small | 13/20 / 500-600 | 0 | Inputs, support text |
| Caption | 12/16 / 500-700 | 0 | Secondary labels, links, nav caption |
| Micro | 11/16 / 500-600 | 0 | Eyebrow, hints, day labels, meta |
| Overline | 10/14 / 700 | 0.12em | Review header label (uppercase) |
| Badge | 10/12 / 700 | 0 | Status tags |

### 2.3 Spacing (4px base)
| Token | px | Usage |
|---:|---:|---|
| `space.1` | 4 | Tight icon gaps |
| `space.2` | 6 | Label gap, dots |
| `space.3` | 8 | Small gaps, chip gap |
| `space.4` | 10 | List gap |
| `space.5` | 12 | Card padding min, section gaps |
| `space.6` | 14 | Standard card padding/input padding |
| `space.7` | 16 | Horizontal screen padding edge (20 in ref content), form gap |
| `space.8` | 20 | Screen horizontal padding (`content`), card-in padding |
| `space.9` | 24 | Sheet top padding, foot bottom |
| `space.10` | 32 | Stage/large gaps |

Screen content padding: **10px top, 20px horizontal, 96px bottom** (to clear floating nav). Sheet screens: top content `10/20/0`, sheet owns bottom.
Section title margin: `22px 4px 10px`.

### 2.4 Radius
| Token | px | Usage |
|---:|---:|---|
| `radius.xs` | 8 | Progress track |
| `radius.sm` | 12 | Keypad key press shape |
| `radius.input` | 14 | Inputs, OTP cells |
| `radius.tile` | 18 | List cards, stat cards, option cards |
| `radius.hero` | 24 | Hero inner card, scan frame, virtual card, logo |
| `radius.shell` | 28 | Hero white shell |
| `radius.sheet` | 32 | Bottom sheet top corners, card-in container |
| `radius.phone` | 36 | Device frame (reference) |
| `radius.pill` | 9999 | Buttons, chips, tags, nav, avatars |

### 2.5 Elevation / Shadows
| Token | Value | Usage |
|---|---|---|
| `shadow.soft` | `0 12px 32px -8px rgba(18,20,20,0.08)` | Cards, nav, sheets, inputs-as-cards |
| `shadow.phone` | `0 32px 64px -16px rgba(18,20,20,0.22), 0 0 0 8px rgba(255,255,255,0.35)` | Reference phone frame only |
| `shadow.button` | `0 4px 12px rgba(18,20,20,0.18)` | Primary button |
| `shadow.avatar` | `0 0 0 2px #FFFFFF` | Small avatar ring |
| `shadow.avatar.lg` | `0 0 0 4px #FFFFFF` | Profile avatar ring |
| `shadow.success` | `0 0 0 8px #FFFFFF` (+ animated ring) | Success badge |
| `shadow.bio` | `0 0 0 10px #FFFFFF` (+ animated ring) | Biometric halo |
| `focus` | `0 0 0 1.5px #121414` | OTP active / focus |

No heavy drop shadows. No dark mode in v1.

### 2.6 Iconography
- Stroke icons, 24x24 viewBox, `fill:none`, `stroke:currentColor`, `stroke-width:2`, round caps/joins.
- Sizes: 18px (nav/topbar/actions), 20px (action grid), 34px (success), 52px (biometric).
- Icon container: 32px circle (top icon), 36px circle (solid/transaction), 36x36 nav hit.
- Style: simple geometric line icons; no filled glyphs except status dots.

### 2.7 Layout Grid
- Mobile frame reference: **360 x 740** (content width 320 after 20px padding).
- Safe areas: status bar 34px top; bottom nav floats 20px above bottom.
- Content max text width for hero copy: 260px.
- Grid: single column; lists 10px gap; stats 2-column 10px gap; action grid 4 columns.

## 3. Core Components (Pixel Spec)

### 3.1 Status Bar
- Height 34px, padding `14px 24px 0`. Left: `9:41` 10/700. Right: signal/wifi/battery glyphs, 10px, letter-spacing 2px.

### 3.2 Top Bar
- Row, space-between, gap 12, margin-bottom 18.
- Left: back icon button 32x32 circle. Center: title 16/600. Right: 32px spacer or action icon.
- Variants: back+title, greeting+bell, title+action, title+solid action.

### 3.3 Buttons
| Variant | Height | Radius | Fill | Text | Border/Shadow | States |
|---|---:|---:|---|---|---|---|
| Primary | 48 | pill | `ink.primary` | 14/600 white | `shadow.button` | hover opacity .9; active scale .99; disabled opacity .35 + no shadow |
| Secondary | 48 | pill | white | 14/600 ink | `shadow.soft` | hover lift -2px; active scale .96 |
| Ghost/Link | auto | pill/text | transparent | 12/600 secondary | none | hover ink.primary |
| Icon button | 32/36 | circle | transparent or solid | icon 18 | solid: obsidian bg | hover bg rgba(0,0,0,.05); active scale .96 |
| Danger text row | 56 row | tile list | white | 14/600 negative | divider | hover input bg |

### 3.4 Inputs
- Min height 46px, radius 14, padding 0 14px, fill `surface.input`, border 1px transparent.
- Text 13/500 ink.primary. Label 11/600 ink.secondary, gap 6.
- Focus: border `ink.primary`, bg white.
- Error: border `semantic.negative`, helper text 11/500 negative.
- Select: same + caret icon right 14px.
- PIN/OTP: see specialized components.

### 3.5 Cards
| Component | Spec |
|---|---|
| Hero shell | white, radius 28, padding 6, shadow.soft |
| Hero card (lime) | `accent.primary`, radius 24, padding 16/16/18, center, shimmer animation allowed |
| Card-in / Form card | white, radius 32, padding 20, shadow.soft, grid gap 14 |
| Task/Transaction row | white, radius 18, padding 12/14, shadow.soft, row gap 12, hover scale 1.01 |
| Option card | white, radius 18, padding 14, shadow.soft, selectable; selected = `0 0 0 2px ink.primary` |
| Stat card | white radius 18 padding 14; first/highlight = lime bg |
| Profile list card | white radius 18, overflow hidden, rows 56px min, divider |

### 3.6 Chips / Tags
- Chip: pill, padding `8px 14px`, 12/600, white + shadow.soft; active = obsidian bg/white text.
- Suggestion chip: same, 11px.
- Tag: pill, padding `5px 10px`, 10/700. Variants: default obsidian, success mint bg/green text, pending peri bg/indigo text, failed red bg `#FEE2E2`/red text (extension).

### 3.7 Bottom Navigation
- Floating pill, centered, bottom 20px. Bg `rgba(255,255,255,.9)`, blur 12px, border 1px white, radius pill, shadow.soft.
- Padding 6px 12px, gap 12. Items 36x36 circle icon 18px.
- Inactive: ink.secondary. Active: obsidian fill, white icon, shadow `0 2px 6px rgba(18,20,20,.2)`, scale 1.08.
- Items: Home, Activity, Cards, Profile. Hide on auth/onboarding/flow-completion screens.

### 3.8 Lists / Transaction Row
- Icon box 36x36 circle. Variants: obsidian+teal glyph, mint bg+green, peri bg+indigo.
- Primary 14/600, secondary 11/500 tertiary. Amount right 14/700 positive/negative.
- Day divider: centered 11/500 secondary, margin 12 0 6.

### 3.9 Keypad / PIN / OTP
- OTP: 6 cells, grid gap 8, each 48px high radius 14, input bg, 18/800 centered. Active cell: white bg + 1.5px ink ring + blinking caret.
- PIN dots: 14px circles, gap 14, inactive `rgba(18,20,20,.15)`, filled obsidian; fill anim pop.
- Numeric pad: 3 columns, key 20/600, padding 11px vertical, muted for `.`; press scale .9 + bg.

### 3.10 Feedback / Status
- Success badge: 76px lime circle, white 8px ring, check icon 34px, pop + ring animation.
- Failure badge (extension): 76px red-soft circle `#FEE2E2`, red icon, same sizing.
- Pending badge (extension): 76px amber-soft `#FEF3C7`, clock icon.
- Empty state: icon box 72, title 20/700, body 13/500 secondary, CTA.

### 3.11 Banners / Disclosure
- Simulated-environment banner (required): pill/card `rgba(255,255,255,.75)` on mint or white surface, 11/600 ink.secondary, dot/accent marker. Text: "Simulated environment — not real money".
- Placement: below status/top area on dashboard; on receipt/result screens near reference. Non-dismissible.

### 3.12 Modals / Sheets
- Bottom sheet: white, radius 32 top, padding 24/20/28, shadow.soft, drag handle 40x4 radius pill `rgba(18,20,20,.12)` (extension).
- Scrim: `rgba(18,20,20,.32)`.

## 4. Motion & Animation (Pixel/Timing Spec)

All motion must respect `prefers-reduced-motion: reduce` (disable non-essential animation; show final states).

| Name | Duration / Easing | From → To | Used on |
|---|---:|---|---|
| `screen-enter` | 600ms / cubic-bezier(.2,.8,.2,1) | opacity 0, y +24 → 1,0 | Phone/screen mount |
| `content-stagger` | 550ms / cubic-bezier(.2,.8,.2,1) | opacity 0, y +16 → 1,0 | Content children; delays .10/.18/.26/.34/.42/.50s |
| `sheet-stagger` | 550ms / cubic-bezier(.2,.8,.2,1) | y +16 → 0 | Sheet children delay .30s |
| `foot-stagger` | 550ms / cubic-bezier(.2,.8,.2,1) | y +16 → 0 | Footer actions .45/.55/.65s |
| `list-stagger` | 500ms / cubic-bezier(.2,.8,.2,1) | y +16 → 0 | List rows .40/.50/.60/.70s |
| `press` | 120-150ms / ease | scale 1 → .96-.99 | Buttons, chips, rows |
| `hover-lift` | 200ms / ease | y 0 → -2px | Secondary chips/buttons/cards |
| `logo-beat` | 2400ms ease-in-out infinite | scale 1 ↔ 1.08 @50% | Splash/welcome logo |
| `dot-progress` | 1500ms infinite | width 7 neutral → 22 obsidian | Splash dots sequence |
| `caret-blink` | 1000ms step-end infinite | opacity 1 ↔ 0 | OTP active cell |
| `pin-pop` | 400ms ease both | scale .4/0 → 1.12 → 1 | PIN dot fill |
| `success-pop` | 700ms cubic-bezier(.2,.8,.2,1) .3s both | scale .4 → 1.12 → 1 | Success badge |
| `success-ring` | 1800ms ease-out 1s infinite | lime ring 0 → 26px fade | Success halo |
| `check-draw` | 600ms ease .8s both | stroke-dashoffset 30 → 0 | Success check |
| `bio-ring` | 2000ms ease-out infinite | lime ring 10 → 30px fade | Biometric |
| `bio-icon-beat` | 2000ms ease-in-out infinite | scale 1 ↔ 1.08 | Fingerprint icon |
| `scan-sweep` | 2600ms ease-in-out infinite | top 12% → 82% → 12% | QR scan line (lime glow) |
| `card-float` | 4000ms ease-in-out infinite | y 0/rot 0 ↔ y -6px/rot -1deg | Virtual card |
| `hero-shimmer` | 5000ms linear infinite | bg-position -200% → 200% | Lime hero card sheen |
| `balance-count` | 1400ms ease-out cubic | 0 → target value | Dashboard balance on reveal |
| `toggle` | 250ms ease | knob left/right + bg change | Switch |
| `chat-bubble-in` | 500ms cubic-bezier(.2,.8,.2,1) both | y +16 opacity 0 → 1 | Messages staggered (0.3s+) |
| `nav-active` | 250ms cubic-bezier(.2,.8,.2,1) | scale/color/bg | Bottom nav selection |

### Motion rules
- No bounce > 1.12 scale. No parallax. No playful springy overshoot except success/pop.
- Duration range 120-700ms for UI; ambient loops 1.5-5s.
- Easing: primary `cubic-bezier(.2,.8,.2,1)`; press linear/ease; shimmer linear.

## 5. Content & Data Formatting
- Currency: `Rs 84,250.00` (PKR, two decimals for balances; whole for keypad entry unless decimals entered).
- Positive: `+Rs 5,710` green. Negative: `-Rs 847` red. Neutral: obsidian.
- Date/time: `27 Nov 2026, 10:12`; day labels `Today`, `Yesterday`.
- Reference: `TXN-YYYYMMDD-####`.
- Phone: masked `+92 3•• ••• ••91`.
- Card: masked `•••• •••• •••• 2872`.
- Avatar initials: 2 chars, obsidian circle.

## 6. Accessibility & Production States
- Touch targets >= 44x44px.
- Text contrast: ink.primary on mint/white passes; ink.secondary used only for secondary text >=11px.
- Visible focus ring for keyboard/web-debug contexts.
- States required for every data screen: loading (skeleton/shimmer), empty, error, offline, permission denied (camera/biometric/notifications).
- Error copy pattern: what happened + what to do next.
- Sensitive values never logged; full PAN never shown.

## 7. Screen Inventory (Storyboard Coverage)
Reference (20): 01 Splash (APP-001), 02 Onboarding (APP-002), 03 Welcome (APP-003), 04 Sign In (AUTH-001), 05 Registration (AUTH-002), 06 OTP Verification (AUTH-003), 07 Create Transaction PIN (AUTH-006), 08 Home Dashboard (WAL-001), 09 Send Recipient (PAY-001), 10 Send Amount (PAY-003), 11 Transfer Review (PAY-004), 12 Transfer Result (PAY-007), 13 Add Money Method (PAY-008), 14 Scan QR (PAY-018), 15 Activity List (TXN-001), 16 Transaction Details (TXN-003), 17 Cards Overview (CARD-001), 18 Profile Overview (PROF-001), 19 Biometric Setup (AUTH-007), 20 AI Assistant (CHAT-001).

New (production-complete): 21 Forgot Password (AUTH-004), 22 Reset Password (AUTH-005), 23 OTP Email/Reset (AUTH-003b), 24 PIN Confirm (AUTH-006b), 25 Enter PIN / Payment Auth (AUTH-008), 26 Biometric Unlock (AUTH-009), 27 Send Result Failed (PAY-007b), 28 Withdraw Method (PAY-011), 29 Withdraw Amount (PAY-012), 30 Withdraw Review/Result (PAY-013), 31 Add Money Amount (PAY-009), 32 Add Money Confirm/Result (PAY-010), 33 Receive / My QR (PAY-019), 34 Notifications (NTF-001), 35 Transaction Filter/Search (TXN-002), 36 Card Details (CARD-002), 37 Create Card (CARD-003), 38 Freeze Card Confirm (CARD-004), 39 Personal Info (PROF-002), 40 Edit Profile (PROF-003), 41 Linked Bank Accounts (PROF-004), 42 Security Center (PROF-005), 43 Change Password (PROF-006), 44 Change PIN (PROF-007), 45 KYC/Verification Status (KYC-001), 46 Help & Support (SUP-001), 47 Empty/No Network/Error States (SYS-001).

Total: 47 screens.

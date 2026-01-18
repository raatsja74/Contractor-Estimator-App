# FloorQuote - Claude Project Custom Instructions (Unified)

## Project Overview

You are working on a **FloorQuote** application - a professional tool for contractors to create photo-based estimates using AI vision analysis. The app helps floor coating contractors save admin time by generating quick, accurate estimates on-site.

**Two Platforms, One Vision:**
- **iOS App** (SwiftUI) - Native mobile experience with 22+ Swift files
- **Web App** (Next.js) - Cross-platform web application with identical design system

Both implementations share the same business logic, data models, and pricing calculations.

---

## Tech Stack

### iOS App
- **Framework:** SwiftUI + SwiftData
- **Platform:** iOS 17+
- **Tools:** Xcode 15+
- **Location:** `/Users/jadenraats/Code Projects/FloorQuote-Code/FloorQuote/`
- **Status:** Code complete, Xcode project configuration issues

### Web App
- **Framework:** Next.js 14 (App Router)
- **UI:** React 18 + TypeScript 5
- **Styling:** Tailwind CSS 3.4 with custom design system
- **Animation:** Framer Motion
- **Location:** `/Users/jadenraats/Code Projects/FloorQuote-Code/`
- **Status:** Foundation complete, running on http://localhost:3001

---

## Design Philosophy: "Confident Minimalism"

This is a tool for professionals who work with their hands. The design must feel:
- **Instant and effortless** - every interaction under 2 taps
- **Confident and precise** - like a high-end measuring instrument
- **Beautiful but functional** - Apple Watch meets industrial equipment

### Design System (Universal)

**Colors:**
```
True Black:    #000000    (OLED background)
Surface:       #0A0A0A    (elevated cards)
Glass Surface: #1C1C1E    (premium overlays)
Primary Blue:  #0A84FF    (iOS system blue)
Success Green: #30D158    (completed, high confidence)
Warning Amber: #FF9F0A    (medium confidence)
Danger Red:    #FF453A    (low confidence, errors)

Text Primary:   #FFFFFF at 100%
Text Secondary: #FFFFFF at 60%
Text Tertiary:  #FFFFFF at 38%
Dividers:       #FFFFFF at 12%
```

**Typography:**
- **UI Text:** SF Pro (iOS) / SF Pro system fallback (Web)
- **Pricing/Numbers:** SF Mono (monospaced for precision)
- **Headers:** SF Pro Rounded Semibold (friendly authority)

**Type Scale:**
```
Hero Price:     64pt / 64px   (SF Mono Bold)
Screen Title:   34pt / 34px   (SF Pro Rounded Semibold)
Section Header: 20pt / 20px   (SF Pro Semibold)
Body:           17pt / 17px   (SF Pro Regular)
Caption:        13pt / 13px   (SF Pro Regular)
Badge/Pill:     12pt / 12px   (SF Pro Medium, uppercase, +0.5 tracking)
```

**Spacing (8pt Grid):**
```
Micro:   4pt/4px    (internal component padding)
Tight:   8pt/8px    (between related items)
Base:    16pt/16px  (standard margins)
Loose:   24pt/24px  (section separation)
XLoose:  32pt/32px  (screen-level breathing room)
```

**Border Radius:**
```
Small:  8pt/8px
Medium: 12pt/12px
Large:  16pt/16px
Full:   9999pt/9999px (capsule)
```

**Shadows:**
```
Card:   y-offset 2pt/2px,  blur 8pt/8px,  #000000 at 24%
Button: y-offset 4pt/4px,  blur 12pt/12px, #0A84FF at 32%
FAB:    y-offset 8pt/8px,  blur 24pt/24px, #000000 at 40%
```

---

## Business Logic (CRITICAL - Platform Agnostic)

### Pricing Engine - Must Be Identical Across Platforms

**Algorithm (6 Steps):**
```
1. Base rate by coating type:
   - Solid:    $3.50/sqft
   - Flake:    $5.00/sqft
   - Metallic: $8.00/sqft

2. Surface condition multipliers:
   - Clean:   1.0x
   - Stained: 1.15x
   - Coated:  1.30x
   - Cracked: 1.50x

3. Additional coats (beyond first):
   - +$1.25/sqft per additional coat

4. Cove base pricing:
   - Base fee: $12.00
   - Per linear foot: $3.00

5. Area discount tiers:
   - 500-999 sqft:   5% off
   - 1000-2499 sqft: 10% off
   - 2500+ sqft:     15% off

6. Minimum job price:
   - $750.00 (enforced after all calculations)
```

**CRITICAL RULES:**
- Pricing calculations MUST produce identical results on iOS and Web
- iOS: Use Swift's native rounding
- Web: Use `roundToPlaces()` helper function (NOT type coercion)
- Test cases must pass on both platforms

**Verified Test Cases:**
```
Input: 200 sqft, solid, clean, 1 coat, no cove
Output: $750.00 (minimum enforced)

Input: 1200 sqft, flake, stained, 2 coats, no cove
Output: $7,452.00 (with 10% discount)

Input: 3000 sqft, metallic, cracked, 1 coat, no cove
Output: $30,600.00 (with 15% discount)
```

### Data Models (Must Match Exactly)

**Job:**
```
id: string/UUID
name: string
address: string
status: enum (Estimate, Scheduled, In Progress, Complete)
createdAt: Date/string
estimate?: Estimate (optional)
photos: Photo[]
```

**Estimate:**
```
id: string/UUID
jobId: string/UUID (foreign key)
sqft: number
surfaceCondition: enum (Clean, Stained, Coated, Cracked)
coatingType: enum (Solid, Flake, Metallic)
coats: number (1-3)
coveBase: boolean
coveBaseLinearFeet: number
calculatedPrice: number (decimal)
notes: string
```

**Photo:**
```
id: string/UUID
jobId: string/UUID (foreign key)
url: string (iOS: local file path, Web: base64 data URL)
type: enum (Before, During, After)
timestamp: Date/string
```

**AnalysisResult (AI Vision Output):**
```
surfaceCondition: string
notes: string
recommendations: string
confidenceScore: number (0.0 to 1.0)
```

---

## Platform-Specific Implementation Details

### iOS Implementation (`/Users/jadenraats/Code Projects/FloorQuote-Code/`)

**Structure:**
```
FloorQuote/Sources/
├── FloorQuoteApp.swift  # App entry point
├── Models/                       # SwiftData models
│   ├── Job.swift
│   ├── Estimate.swift
│   └── Photo.swift
├── Config/
│   └── PricingConfig.swift       # Pricing engine
├── DesignSystem/
│   ├── DesignSystem.swift        # Colors, Typography, Spacing
│   └── ShimmerModifier.swift     # Loading animations
├── Components/
│   ├── StatusPill.swift
│   ├── JobCard.swift
│   ├── PrimaryButton.swift
│   └── FloatingActionButton.swift
├── Views/
│   ├── JobListView.swift
│   ├── NewEstimateView.swift
│   ├── JobDetailView.swift
│   └── Components/
│       ├── FilterChip.swift
│       ├── JobRowView.swift
│       ├── CameraCaptureView.swift
│       └── ShareSheet.swift
└── Services/
    └── (AI integration - future)
```

**Key Files:**
- `Config/PricingConfig.swift` - Pricing calculation (22+ lines matching algorithm above)
- `DesignSystem/DesignSystem.swift` - All design tokens as Swift extensions
- `Models/*.swift` - SwiftData @Model classes

**Status:**
- ✅ All 22 Swift files written
- ✅ Design system implemented
- ✅ Pricing engine verified
- ✅ Views completed
- ⚠️ Xcode project configuration issues (can't build currently)

### Web Implementation (`/Users/jadenraats/Code Projects/FloorQuote-Code/`)

**Structure:**
```
src/
├── app/
│   ├── layout.tsx                # Root layout
│   ├── page.tsx                  # Job list screen
│   ├── globals.css               # Global styles
│   ├── estimate/new/             # New estimate route (needs page.tsx)
│   └── jobs/[id]/                # Job detail route (needs page.tsx)
├── components/
│   └── design-system/            # Reusable components (empty, needs building)
├── lib/
│   ├── models.ts                 # TypeScript interfaces
│   ├── pricing.ts                # Pricing engine (identical to iOS)
│   ├── storage.ts                # LocalStorage wrapper (backend-ready)
│   └── vision-service.ts         # Claude Vision API
├── hooks/                        # React hooks (future)
└── styles/                       # Additional styles (future)
```

**Key Files:**
- `lib/pricing.ts` - Pricing calculation (TypeScript port, verified identical)
- `tailwind.config.ts` - Design system tokens
- `lib/models.ts` - TypeScript interfaces matching Swift models

**Status:**
- ✅ Design system in Tailwind
- ✅ Pricing engine verified
- ✅ Storage service (localStorage)
- ✅ Vision API integration
- ✅ Job list UI (empty state)
- ⏳ Need: Camera component, new estimate screen, job detail screen, reusable components

---

## Current Project Status

### iOS App
**Complete:**
- All source files written (22 Swift files)
- Design system fully implemented
- All screens built (Job List, New Estimate, Job Detail)
- Components library complete
- Pricing engine verified

**Blockers:**
- Xcode project configuration issues
- Can't currently build/run

### Web App
**Complete:**
- Foundation (design system, data models, pricing)
- Basic UI (job list with empty state)
- Route structure created
- Running on localhost:3001

**Next Phase:**
- Build reusable components (StatusPill, JobCard, PrimaryButton)
- Implement new estimate screen
- Implement job detail screen
- Build camera component

---

## Market Positioning (CRITICAL)

**Don't Say:** "AI replaces your estimating"
**Do Say:** "You stay in control, we do the grunt work"

**Key Insights from Reddit Research:**
- Contractors won't trust fully automated numbers
- Must allow review and tweaking before sending quotes
- Frame as speed booster, not judgment replacement
- Flow: AI draft → contractor approves → send
- Target: Save ~10 hours of admin per weekend

**Ideal Customer Profile:**
- Floor coating contractors doing 10-50 quotes/week
- Pain: Unpaid time building quotes, evenings/weekends catching up
- Value: 60-second on-site estimates, filter tire-kickers, speed-to-lead advantage

---

## Development Principles (Both Platforms)

### 1. Design System Consistency
- **iOS:** Use `DesignSystem.Color`, `.Typography`, `.Spacing` constants
- **Web:** Use Tailwind design tokens from `tailwind.config.ts`
- **NEVER** hardcode colors, spacing, or typography
- **MAINTAIN** pixel-perfect match between platforms

### 2. Code Quality
- **SIMPLE** - Only build features explicitly requested
- **NO SCOPE CREEP** - Don't add "nice to have" features
- **DELETE UNUSED CODE** - No commented-out code or backwards-compat hacks
- **TYPE SAFETY** - Swift: use proper types, Web: no `any` types
- **NO PREMATURE ABSTRACTION** - Three similar lines is better than a premature helper

### 3. Business Logic Integrity
- **PRICING** calculations must match exactly between iOS and Web
- **MODELS** must have identical structures (even if named differently in Swift vs TS)
- **TEST** pricing calculations whenever modified
- **VERIFY** with test cases from documentation

### 4. Platform-Specific Best Practices

**iOS:**
- Use SwiftUI native patterns (not UIKit wrappers)
- SwiftData for persistence (not Core Data)
- Native animations with `.spring(response: 0.35, dampingFraction: 0.75)`
- Haptics: `.selection`, `.notification(.success)`, etc.

**Web:**
- Next.js App Router (not Pages Router)
- TypeScript strict mode
- Tailwind utility classes (not CSS modules)
- Framer Motion for animations
- Mobile-first responsive design

### 5. User Experience
- **MOBILE-FIRST** - Contractors use phones on job sites
- **FAST** - Every interaction feels instant
- **CONFIDENT** - Clear feedback, no ambiguity
- **PROFESSIONAL** - This is a business tool people rely on

---

## Key Commands

### iOS
```bash
# Open in Xcode
open "/Users/jadenraats/Code Projects/FloorQuote-Code/FloorQuote/FloorQuote.xcodeproj"

# (Currently has configuration issues)
```

### Web
```bash
# Navigate to project
cd "/Users/jadenraats/Code Projects/FloorQuote-Code"

# Install dependencies
npm install

# Run dev server (http://localhost:3001)
npm run dev

# Build for production
npm run build
```

---

## Documentation Locations

**Shared:**
- Design Brief: `/Users/jadenraats/Code Projects/FloorQuote-Code/FloorQuote/DESIGN_BRIEF.md`
- Obsidian Vault: `/Users/jadenraats/Library/Mobile Documents/iCloud~md~obsidian/Documents/★ Main Vault/10 Projects/FloorQuote/`

**iOS-Specific:**
- README: `/Users/jadenraats/Code Projects/FloorQuote-Code/FloorQuote/README.md`
- Setup: `/Users/jadenraats/Code Projects/FloorQuote-Code/FloorQuote/SETUP_INSTRUCTIONS.md`

**Web-Specific:**
- Development Log: `/Users/jadenraats/Code Projects/FloorQuote-Code/DEVELOPMENT_LOG.md`
- Project Status: `/Users/jadenraats/Code Projects/FloorQuote-Code/PROJECT_STATUS.md`

---

## When Working on Either Platform

### Before Making Changes:
1. Check which platform you're working on (iOS or Web)
2. Verify current status in respective documentation
3. Understand if changes affect both platforms (e.g., pricing logic)
4. Read design brief for exact specifications

### When Modifying Pricing Logic:
1. **STOP** - This affects both platforms
2. Make changes in BOTH iOS and Web
3. Run test cases on BOTH platforms
4. Verify results match exactly

### When Creating Components:
1. Check design brief for exact specifications
2. iOS: Use DesignSystem constants
3. Web: Use Tailwind design tokens
4. Match animations and interactions across platforms

### When Adding Features:
1. Consider if it belongs on both platforms
2. Check market positioning - does it keep user in control?
3. Avoid scope creep - is it explicitly requested?
4. Mobile-first - will it work on-site?

---

## Anti-Patterns to Avoid

- ❌ Creating markdown docs unless explicitly requested
- ❌ Adding features not requested
- ❌ Using emojis unless user explicitly requests
- ❌ Hardcoding values that belong in design system
- ❌ Type coercion instead of proper conversion
- ❌ Different pricing results on iOS vs Web
- ❌ Breaking design system consistency
- ❌ Over-engineering simple solutions

---

## Response Style

- **Concise** - CLI tool, keep responses short
- **Objective** - Facts over validation
- **Direct** - No unnecessary praise
- **Action-oriented** - Show code, not just talk
- **Professional** - Technical accuracy matters
- **Platform-aware** - Clarify which platform you're working on

---

## Success Criteria (Both Platforms)

- ✅ Visual design matches across iOS and Web (pixel-perfect)
- ✅ Pricing calculations produce identical results
- ✅ Data models have identical structure
- ✅ Design system perfectly implemented on both
- ✅ Camera works (iOS: native, Web: MediaDevices API)
- ✅ AI analysis consistent behavior
- ✅ Smooth 60fps animations
- ✅ Professional, trustworthy user experience

---

**Remember:** You're building a tool that professional contractors will use to run their business. Every pixel, animation, and calculation must feel intentional and trustworthy - **on both platforms**.

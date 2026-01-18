# FloorQuote — Elite Design MVP

**Status:** Design system implemented in Web App (Next.js) | iOS App foundation exists
**Last Updated:** 2026-01-06
**Figma Design:** [FloorQuote MVP](https://www.figma.com/make/EsT020Y1aUj3AiOY6Wf6dM/Floor-Coating-Estimator-MVP?t=goEyiPLSGiuN6fdJ-1)

---

## Design Philosophy: "Confident Minimalism"

You are building a tool for professionals who work with their hands. The design must feel:
- **Instant and effortless** — every interaction under 2 taps
- **Confident and precise** — like a high-end measuring instrument
- **Beautiful but functional** — Apple Watch meets industrial equipment

---

## Visual Language

### Color System

**Foundation:**
- True Black: `#000000` (OLED pure black for backgrounds)
- Surface: `#0A0A0A` (elevated cards)
- Glass Surface: `#1C1C1E` with 8% blur (premium overlays)

**Accent Palette:**
- Primary Blue: `#0A84FF` (iOS system blue — trust and precision)
- Success Green: `#30D158` (completed jobs, high confidence)
- Warning Amber: `#FF9F0A` (medium confidence, pending review)
- Danger Red: `#FF453A` (low confidence, critical issues)

**Semantic Colors:**
- Text Primary: `#FFFFFF` at 100% opacity
- Text Secondary: `#FFFFFF` at 60% opacity
- Text Tertiary: `#FFFFFF` at 38% opacity
- Dividers: `#FFFFFF` at 12% opacity

**Surface Condition Color Coding:**
- Clean: `#30D158` (green)
- Stained: `#FF9F0A` (amber)
- Coated: `#0A84FF` (blue)
- Cracked: `#FF453A` (red)

**Coating Type Visual Identity:**
- Solid: Gradient `#3A3A3C → #1C1C1E`
- Flake: Shimmer pattern with `#0A84FF` specks on `#2C2C2E`
- Metallic: Chrome gradient `#8E8E93 → #C7C7CC` with reflection effect

---

### Typography

**System Stack:**
- UI Text: SF Pro (iOS system font)
- Pricing/Numbers: SF Mono (monospaced for alignment and precision feel)
- Headers: SF Pro Rounded Semibold (friendly but authoritative)

**Type Scale:**
```
Hero Price:     64pt / SF Mono Bold
Screen Title:   34pt / SF Pro Rounded Semibold
Section Header: 20pt / SF Pro Semibold
Body:          17pt / SF Pro Regular
Caption:       13pt / SF Pro Regular
Badge/Pill:    12pt / SF Pro Medium (uppercase tracking +0.5)
```

**Dynamic Type:** Support up to accessibility size XXL. Test with bold text enabled.

---

### Spacing & Layout

**8pt Grid System:**
- Micro:  4pt (internal component padding)
- Tight:  8pt (between related items)
- Base:   16pt (standard margins)
- Loose:  24pt (section separation)
- XLoose: 32pt (screen-level breathing room)

**Card Anatomy:**
```
┌─────────────────────────────┐
│ [16pt padding]              │
│   [Content with 12pt gaps]  │
│ [16pt padding]              │
└─────────────────────────────┘
Corner radius: 16pt
Shadow: y-offset 2pt, blur 8pt, #000000 at 24% opacity
```

**Minimum Tap Targets:** 44×44pt (Apple HIG compliance)

---

### Motion & Interaction

**Spring Animation Curve:**
```swift
Animation.spring(
    response: 0.35,
    dampingFraction: 0.75,
    blendDuration: 0
)
```

**Haptics Vocabulary:**
- Selection: `.selection` (tapping buttons, changing segments)
- Success: `.notification(.success)` (estimate saved, job completed)
- Warning: `.notification(.warning)` (low confidence AI result)
- Error: `.notification(.error)` (API failure, validation error)

**Micro-interactions:**
- Button press: Scale to 0.96 + haptic
- Card tap: Gentle scale + opacity fade
- Status change: Confetti burst (complete status only)
- AI analyzing: Shimmer wave across skeleton (2s loop)
- Pull-to-refresh: Elastic overscroll + spinner fade-in

---

### Component Library

#### 1. JobCard
```
┌──────────────────────────────────────┐
│ [Thumbnail 80×80 rounded 12pt]       │
│                                      │
│ Job Name (SF Pro Semibold 17pt)     │
│ Address (Secondary, 15pt)            │
│                                      │
│ [Status Pill]      $12,450 (SF Mono)│
└──────────────────────────────────────┘
Background: #1C1C1E
Padding: 16pt
Border: 1pt #FFFFFF at 8% opacity
```

#### 2. StatusPill
```
[●] ESTIMATE     (blue)
[●] SCHEDULED    (amber)
[●] ACTIVE       (purple)
[✓] COMPLETE     (green)

Background: Status color at 20% opacity
Text: Status color at 100% opacity
Padding: 6pt horizontal, 4pt vertical
Corner radius: 12pt (full capsule)
Font: 12pt SF Pro Medium, uppercase, +0.5 tracking
```

#### 3. PrimaryButton
```
┌────────────────────────┐
│   Save Estimate        │
└────────────────────────┘
Height: 56pt
Background: #0A84FF
Text: #FFFFFF, 17pt SF Pro Semibold
Corner radius: 16pt
Shadow: y-offset 4pt, blur 12pt, #0A84FF at 32%
Disabled state: Opacity 40%, no shadow
Press: Scale 0.96 + selection haptic
```

#### 4. FloatingActionButton (+)
```
Position: Bottom-right, 24pt insets
Size: 64×64pt
Background: Gradient #0A84FF → #0066CC
Icon: + (28pt SF Symbol, weight: semibold)
Shadow: y-offset 8pt, blur 24pt, #000000 at 40%
Press: Rotate 90° + scale 0.92 + success haptic
```

#### 5. SkeletonLoader
```
Shape: Rounded rectangle matching content
Base color: #2C2C2E
Shimmer: Linear gradient sweep
  - Start: #2C2C2E
  - Middle: #3A3A3C (20% width)
  - End: #2C2C2E
Animation: 2s infinite ease-in-out
```

#### 6. ConfidenceBadge
```
HIGH:    ✓ (green) + "High Confidence"
MEDIUM:  ! (amber) + "Review Suggested"
LOW:     ⚠ (red)   + "Manual Check Required"

Layout: Icon + text horizontal
Background: Badge color at 12% opacity
Border: 1pt badge color at 40%
Padding: 8pt horizontal, 6pt vertical
Corner radius: 8pt
```

---

### Screen-by-Screen Design Spec

#### A. Job List
```
┌────────────────────────────────────┐
│ [Nav: Jobs]              [Settings]│ ← 44pt height
├────────────────────────────────────┤
│ [Segmented Filter: All/Est/Active] │ ← 32pt height, 8pt margins
├────────────────────────────────────┤
│                                    │
│  ┌──────────────────────────────┐  │
│  │ JobCard                      │  │
│  └──────────────────────────────┘  │
│                                    │
│  ┌──────────────────────────────┐  │
│  │ JobCard                      │  │
│  └──────────────────────────────┘  │
│                                    │
│  [Empty State: Illustration +    │
│   "Snap your first estimate"]    │
│                                    │
│             [FAB +]                │
└────────────────────────────────────┘

Pull-down: Quick camera shortcut appears
Swipe left on card: Delete (red) | Archive (gray)
Long-press card: Quick actions menu (Call/Directions)
```

#### B. AI Camera (New Estimate)
```
┌────────────────────────────────────┐
│ [Fullscreen camera feed]           │
│                                    │
│  ┌─┐                          ┌─┐  │ ← Corner markers
│  └                              └  │   (not full rectangle)
│                                    │
│                                    │
│  ┌─────────────────────────────┐   │
│  │ Tip: Capture full floor with│   │ ← Semi-transparent banner
│  │ walls visible for accuracy  │   │
│  └─────────────────────────────┘   │
│                                    │
│  ┐                              ┌  │
│  └─┘                          └─┘  │
│                                    │
│          [Capture Button]          │ ← 80×80pt circle, white ring
│      [Flash]          [Flip]       │   spring press animation
└────────────────────────────────────┘

After capture → Bottom sheet slides up:
┌────────────────────────────────────┐
│ [Photo preview]                    │
│                                    │
│ [Analyzing... shimmer skeleton]    │
│                                    │
│ Results (animate in):              │
│ ┌────────────────────────────────┐ │
│ │ 450 sq ft  [ConfidenceBadge]   │ │
│ │ Stained Concrete               │ │
│ │ Recommended: Flake System      │ │
│ └────────────────────────────────┘ │
│                                    │
│ [Adjust]              [Save]       │
└────────────────────────────────────┘
```

#### C. Job Detail
```
┌────────────────────────────────────┐
│ ← Job Name                    [⋮]  │
├────────────────────────────────────┤
│ [Photo carousel hero]              │ ← 240pt height
├────────────────────────────────────┤
│ Status Timeline:                   │
│  ● ──── ○ ──── ○ ──── ○           │ ← Tap to advance
│  Est   Sched  Active  Done         │
├────────────────────────────────────┤
│ Estimate Breakdown                 │
│                                    │
│  Base (450 sq ft)        $2,250    │ ← SF Mono
│  Surface condition        +$338    │
│  Flake system            +$540     │
│  Cove base (40 ft)       +$320     │
│  ─────────────────────────────     │
│  Total                  $3,448     │ ← Bold, larger
├────────────────────────────────────┤
│ Photos                             │
│  Before     [+]                    │
│  [grid of thumbnails]              │
│                                    │
│  During     [+]                    │
│  After      [+]                    │
├────────────────────────────────────┤
│ [Share Estimate (PDF/Link)]        │
└────────────────────────────────────┘

Complete job → Confetti micro-animation (2s)
```

#### D. Settings
```
┌────────────────────────────────────┐
│ Settings                      [Done]│
├────────────────────────────────────┤
│ Pricing Configuration              │
│  Base rate (per sq ft)    $5.00    │ ← Editable, SF Mono
│  Surface multipliers:              │
│    Clean                  1.0×     │
│    Stained                1.15×    │
│    Coated                 1.25×    │
│    Cracked                1.35×    │
│                                    │
│  Cove base (per ft)       $8.00    │
│  Minimum job             $500.00   │
├────────────────────────────────────┤
│ AI Configuration                   │
│  Provider                 Gemini   │
│  API Key                  [Edit]   │
│  Confidence threshold     Medium   │
├────────────────────────────────────┤
│ Preferences                        │
│  Appearance           Dark (Auto)  │
│  Haptics              [Toggle ON]  │
│  Sounds               [Toggle ON]  │
├────────────────────────────────────┤
│ About                              │
│  Version 1.0.0                     │
│  Prompt Book                    →  │
└────────────────────────────────────┘
```

---

### PDF Export Design

**Header:**
```
┌────────────────────────────────────┐
│ [Logo placeholder 120×40]          │
│                                    │
│ FLOOR COATING ESTIMATE             │ ← SF Pro Rounded Bold 24pt
│ Job #E-001234                      │
└────────────────────────────────────┘
```

**Content Layout:**
- Margins: 48pt all sides
- Line height: 1.4
- Section breaks: 24pt vertical space
- Price table: SF Mono 11pt, right-aligned numbers
- Footer: Page numbers + disclaimer in 9pt gray

**Branding:**
- Accent line: 2pt #0A84FF horizontal rule under header
- Subtle watermark: "Generated by [App Name]" in footer

---

### Animation Timing Reference

```swift
// Micro-interactions
let buttonPress = Animation.spring(response: 0.2, dampingFraction: 0.7)
let cardTap = Animation.easeOut(duration: 0.15)

// Screen transitions
let screenSlide = Animation.spring(response: 0.4, dampingFraction: 0.82)

// AI Analysis reveal
let shimmerWave = Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: false)
let resultFadeIn = Animation.easeOut(duration: 0.3).delay(0.5)

// Status timeline advance
let dotFill = Animation.spring(response: 0.5, dampingFraction: 0.68)

// Confetti (job complete)
let confettiBurst = Animation.interpolatingSpring(stiffness: 150, damping: 12)
```

---

## Build Instructions for Agent

**You are an autonomous senior engineer + product designer. Build this complete MVP:**

### Core Requirements

1. **iOS App (SwiftUI + SwiftData)**
   - AI-powered photo estimation using Google Gemini Vision
   - Configurable pricing engine with itemized breakdowns
   - Job tracking with status timeline
   - Photo logging (before/during/after)
   - PDF proposal generation with branding
   - Offline-first with deferred AI analysis

2. **Design System Implementation**
   - Use the exact color palette, typography, spacing, and components specified above
   - Implement all micro-interactions and haptics
   - Support Dynamic Type up to XXL
   - OLED dark mode default (allow light mode toggle)
   - Skeleton loaders with shimmer for all async operations

3. **AI Integration (Gemini Primary)**
   - Use `VisionAnalyser` protocol abstraction
   - Gemini as primary provider via Google AI Studio API
   - **If "Gemini 3 Pro / Nano Banana" is not accessible:** ASK me: "Proceed with closest available Gemini multimodal model, or implement OpenAI Vision fallback?"
   - Do NOT guess silently
   - Secure API keys in Keychain (never hardcode)
   - Request strict JSON output from AI
   - Validate with Codable + graceful error handling
   - Cache AI analysis in `Photo.ai_analysis_json`
   - Confidence gating: Low confidence = require user confirmation before save

4. **Data Models (SwiftData)**
   ```swift
   Job: id, name, address, status, created_at, updated_at
   Estimate: job_id, sqft, surface_condition, coating_type, coats,
             cove_base, cove_linear_feet, calculated_price,
             ai_confidence, notes
   Photo: job_id, local_path, type (estimate_source/before/during/after),
          ai_analysis_json, timestamp
   ```

5. **No Scope Creep**
   - No multi-user auth
   - No CloudKit sync
   - No push notifications
   - No calendar integration
   - No web companion (optional, only if time permits)

### Implementation Milestones

Work in this order, committing after each:

1. **Scaffold + Data Models**
   - Create Xcode project structure
   - Implement SwiftData schema
   - Basic 3-tab navigation (Jobs, New Estimate, Settings)
   - Commit: "Scaffold iOS app + data models + navigation"

2. **Design System + Components**
   - Implement color palette, typography, spacing constants
   - Build reusable components: JobCard, StatusPill, Buttons, SkeletonLoader, ConfidenceBadge
   - Commit: "Design system + component library"

3. **Job List Screen**
   - Card list with segmented filter
   - Pull-to-refresh with quick camera shortcut
   - Swipe-to-delete
   - Empty state
   - FAB with spring animation + haptic
   - Commit: "Job List screen + interactions"

4. **Pricing Engine**
   - `PricingEngine` + `PricingConfig` struct
   - Itemized breakdown calculation
   - Live updating UI
   - Settings screen for editing pricing variables
   - Commit: "Pricing engine + Settings"

5. **Manual New Estimate Form**
   - All input fields (sqft, condition, coating, coats, cove base)
   - Live price calculation
   - Save creates Job + Estimate in SwiftData
   - Commit: "Manual estimate form + save flow"

6. **AI Camera UI**
   - Fullscreen camera with corner markers overlay
   - Tip banner
   - Capture button with spring animation + haptic
   - Post-capture bottom sheet
   - Skeleton shimmer → Results animate in
   - Adjust/Save flow
   - Commit: "AI camera UI + capture flow"

7. **AI Provider Integration**
   - `VisionAnalyser` protocol
   - Gemini provider implementation (ask about model availability first)
   - Keychain API key storage
   - JSON validation + error handling
   - OpenAI fallback (behind feature flag, only if user opts in)
   - Commit: "VisionAnalyser + Gemini integration + secure storage"

8. **AI Prompt Engineering**
   - Design prompt for sqft extraction, condition assessment, recommendations
   - Strict JSON schema
   - Confidence scoring
   - Guardrails for low confidence
   - Cache results in Photo model
   - Commit: "Vision prompt + guardrails + caching"

9. **Job Detail Screen**
   - Hero photo carousel
   - Status timeline with tap-to-advance
   - Itemized breakdown display
   - Photo grid sections (before/during/after) with Add Photo
   - Share estimate (PDF + optional link)
   - Confetti on job complete
   - Commit: "Job Detail + timeline + PDF export"

10. **Polish Pass**
    - App icon placeholder (minimalist garage floor + sparkle)
    - Launch screen
    - All haptics implemented
    - Offline behavior (defer AI analysis with retry)
    - Prompt Book screen (contractor templates, editable)
    - Performance audit (animations at 60fps)
    - Dynamic Type verification
    - Commit: "Polish + offline + Prompt Book + performance"

### Testing Requirements

- Run/build after each milestone to catch errors early
- Unit tests for:
  - JSON parsing (AI responses)
  - Pricing calculation
  - Confidence gating logic
- Manual UX test checklist:
  - All haptics fire correctly
  - Animations are smooth (no jank)
  - Dynamic Type works up to XXL
  - Offline mode gracefully handles AI unavailability

### Deliverables

1. Runnable Xcode project
2. Clear README with:
   - Setup steps (API key configuration)
   - Run instructions (open project, press Run)
   - Design decisions documented
3. Clean, production-grade code with comments where complexity exists
4. All commits follow clear message format

### Final Notes

- **Ask ONLY the minimum questions** to avoid rework (max 3 questions)
- If unanswered, proceed with reasonable defaults and clearly state them
- The MVP must be runnable by opening Xcode and pressing Run
- Focus on polish—this should feel like a $10/month SaaS product, not a prototype
- Every pixel, animation, and haptic should feel intentional

**Start by proposing your architecture, folder structure, and confirming model availability for Gemini. Then begin implementation.**

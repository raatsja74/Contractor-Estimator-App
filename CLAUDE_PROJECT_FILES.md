# Essential Files for Claude Project (Unified - iOS + Web)

Add these files to your Claude Project for the complete FloorQuote application context. This covers **both iOS and Web** implementations.

---

## 🔴 CRITICAL - Must Add First (Core Context)

### 1. `CLAUDE_PROJECT_INSTRUCTIONS.md` (This folder)
**Purpose:** Unified custom instructions covering both iOS and Web platforms
**Why:** Single source of truth for design system, business logic, and development principles
**Platform:** Both

### 2. **iOS: `FloorQuote/Sources/Config/PricingConfig.swift`**
**Purpose:** Swift implementation of pricing engine
**Why:** Reference implementation that Web must match exactly
**Platform:** iOS

### 3. **Web: `../src/lib/pricing.ts`**
**Purpose:** TypeScript implementation of pricing engine
**Why:** Must produce identical results to iOS version
**Platform:** Web

### 4. **iOS: `FloorQuote/Sources/Models/Job.swift`**
**Purpose:** SwiftData Job model
**Why:** Defines core data structure
**Platform:** iOS

### 5. **Web: `../src/lib/models.ts`**
**Purpose:** TypeScript interfaces for all data models
**Why:** Must match iOS models exactly
**Platform:** Web

### 6. `DESIGN_BRIEF.md` (This folder)
**Purpose:** Complete design specification with visual language, components, animations
**Why:** Source of truth for all design decisions on both platforms
**Platform:** Both

---

## 🟡 IMPORTANT - Should Add (Implementation Context)

### 7. **iOS: `FloorQuote/Sources/DesignSystem/DesignSystem.swift`**
**Purpose:** Swift design system constants (colors, typography, spacing, animations)
**Why:** Shows how design tokens are implemented in Swift
**Platform:** iOS

### 8. **Web: `../tailwind.config.ts`**
**Purpose:** Tailwind design system tokens
**Why:** Web equivalent of iOS DesignSystem.swift, must match exactly
**Platform:** Web

### 9. **iOS: `FloorQuote/Sources/Views/JobListView.swift`**
**Purpose:** Main job list screen implementation
**Why:** Example of complete screen with design system
**Platform:** iOS

### 10. **Web: `../src/app/page.tsx`**
**Purpose:** Job list screen (currently empty state)
**Why:** Web equivalent, shows current progress
**Platform:** Web

### 11. **iOS: `FloorQuote/Sources/Components/JobCard.swift`**
**Purpose:** Reusable job card component
**Why:** Example of component following design system
**Platform:** iOS

### 12. **Web: `../src/lib/storage.ts`**
**Purpose:** Data persistence layer
**Why:** Shows backend-ready architecture
**Platform:** Web

---

## 🟢 USEFUL - Context & Status (Optional but Recommended)

### 13. **Web: `../PROJECT_STATUS.md`**
**Purpose:** Current web app state, what's complete, what needs building
**Why:** Quick reference for web app progress
**Platform:** Web

### 14. **iOS: `README.md`** (This folder)
**Purpose:** iOS app overview and features
**Why:** High-level context for iOS version
**Platform:** iOS

### 15. **Web: `../DEVELOPMENT_LOG.md`**
**Purpose:** Detailed technical history and test cases
**Why:** Deep context on web implementation decisions
**Platform:** Web

### 16. **iOS: `FloorQuote/Sources/Models/Estimate.swift`**
**Purpose:** Estimate model with pricing calculations
**Why:** Shows how pricing integrates with data model
**Platform:** iOS

### 17. **iOS: `FloorQuote/Sources/Views/NewEstimateView.swift`**
**Purpose:** New estimate screen with form
**Why:** Complete screen implementation example
**Platform:** iOS

### 18. **Web: `../src/lib/vision-service.ts`**
**Purpose:** Claude Vision API integration
**Why:** Shows AI integration approach
**Platform:** Web

---

## 📁 Reference Files (Project Root)

### 19. Market Research
**Path:** `/Users/jadenraats/Code Projects/FloorQuote-Code/Reddit Market Research.md`
**Purpose:** User needs and positioning insights
**Why:** Understanding contractor pain points and market validation

### 20. Competitor Analysis
**Path:** `/Users/jadenraats/Code Projects/FloorQuote-Code/Competitor Analysis.md`
**Purpose:** Competitive landscape
**Why:** Strategic positioning context

### 21. Web App Review
**Path:** `/Users/jadenraats/Library/Mobile Documents/iCloud~md~obsidian/Documents/★ Main Vault/10 Projects/FloorQuote/Web App Development Review.md`
**Purpose:** Web app development status
**Why:** Current state summary

---

## 📋 Quick Add Checklists

### Minimum Viable Context (6 files - Start Here)
```
✓ CLAUDE_PROJECT_INSTRUCTIONS.md
✓ DESIGN_BRIEF.md
✓ iOS: Config/PricingConfig.swift
✓ Web: src/lib/pricing.ts
✓ iOS: Models/Job.swift
✓ Web: src/lib/models.ts
```

### Recommended Full iOS Context (11 files)
```
✓ All from "Minimum" above
✓ iOS: DesignSystem/DesignSystem.swift
✓ iOS: Views/JobListView.swift
✓ iOS: Views/NewEstimateView.swift
✓ iOS: Components/JobCard.swift
✓ iOS: Models/Estimate.swift
✓ iOS: README.md
```

### Recommended Full Web Context (11 files)
```
✓ All from "Minimum" above
✓ Web: tailwind.config.ts
✓ Web: src/app/page.tsx
✓ Web: src/lib/storage.ts
✓ Web: src/lib/vision-service.ts
✓ Web: PROJECT_STATUS.md
✓ Web: DEVELOPMENT_LOG.md
```

### Complete Unified Context (21 files)
```
✓ All iOS files above
✓ All Web files above
✓ Market Research (Obsidian)
✓ Competitor Analysis (Obsidian)
✓ Web App Review (Obsidian)
```

---

## 🗂️ File Organization by Purpose

### Business Logic (Must Match Exactly)
- iOS: `Config/PricingConfig.swift`
- Web: `src/lib/pricing.ts`
- iOS: `Models/Job.swift`, `Models/Estimate.swift`, `Models/Photo.swift`
- Web: `src/lib/models.ts`

### Design System (Must Match Exactly)
- Shared: `DESIGN_BRIEF.md`
- iOS: `DesignSystem/DesignSystem.swift`
- Web: `tailwind.config.ts`

### UI Implementation
- iOS: `Views/*.swift`, `Components/*.swift`
- Web: `src/app/*.tsx`, `src/components/**/*.tsx`

### Project Context
- iOS: `README.md`
- Web: `PROJECT_STATUS.md`, `DEVELOPMENT_LOG.md`
- Shared: `CLAUDE_PROJECT_INSTRUCTIONS.md`

### Market Context
- Obsidian: Market Research, Competitor Analysis

---

## 📊 File Sizes Reference

**Critical Files:**
```
CLAUDE_PROJECT_INSTRUCTIONS.md     ~15 KB  ⭐ Unified instructions
DESIGN_BRIEF.md                    ~20 KB  ⭐ Design spec
iOS: Config/PricingConfig.swift     ~2 KB  ⭐ Pricing (Swift)
Web: src/lib/pricing.ts             ~3 KB  ⭐ Pricing (TS)
iOS: Models/Job.swift               ~1 KB  ⭐ Data model
Web: src/lib/models.ts              ~2 KB  ⭐ Data models
```

**Important Files:**
```
iOS: DesignSystem/DesignSystem.swift ~4 KB  📎 Design tokens (Swift)
Web: tailwind.config.ts              ~2 KB  📎 Design tokens (TS)
iOS: Views/JobListView.swift         ~5 KB  📎 Screen example
Web: src/app/page.tsx                ~5 KB  📎 Screen example
```

**Total Recommended (All 21 files):** ~100-120 KB (easily fits in Claude context)

---

## 🚫 Files NOT to Add

### iOS
- `FloorQuote.xcodeproj/*` - Xcode config (too large, binary files)
- `Assets.xcassets/*` - Images (too large, not needed for code)
- `Preview Assets.xcassets/*` - Preview images
- `.DS_Store` - System file

### Web
- `node_modules/*` - Dependencies (too large)
- `.next/*` - Build artifacts
- `package-lock.json` - Lock file (too large)
- `next-env.d.ts` - Auto-generated

### Both
- `.git/*` - Version control (too large)
- `.claude/*` - Claude cache

---

## 🎯 How to Use This List

### Working on iOS Only:
1. Add "Minimum Viable Context" (6 files)
2. Add "Recommended Full iOS Context" (11 files total)
3. Include Design Brief and Market Research

### Working on Web Only:
1. Add "Minimum Viable Context" (6 files)
2. Add "Recommended Full Web Context" (11 files total)
3. Include Design Brief and Market Research

### Working on Both Platforms:
1. Add "Complete Unified Context" (21 files)
2. This gives full understanding of both implementations
3. Critical when working on shared business logic

### Working on New Features:
1. Start with "Minimum Viable Context"
2. Add relevant screen files (iOS: Views/*, Web: app/*)
3. Add Market Research for product decisions

---

## 💡 Pro Tips

1. **Pricing Changes:** Always add BOTH `PricingConfig.swift` AND `pricing.ts`
2. **Design Changes:** Always add BOTH `DesignSystem.swift` AND `tailwind.config.ts`
3. **Data Model Changes:** Always add BOTH iOS Models AND Web `models.ts`
4. **Feature Planning:** Include Market Research and Competitor Analysis
5. **Bug Fixing:** Include relevant screen files from the platform you're debugging

---

This unified approach ensures Claude has complete context for both platforms while maintaining clarity about which files belong to which implementation.

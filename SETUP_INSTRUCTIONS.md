# Setup Instructions

**Note:** The iOS version encountered Xcode project configuration issues. Development has shifted to a **Web App** using Next.js with identical design system.

**Web App Location:** `/Users/jadenraats/Code Projects/FloorQuote-Code/`
**Status:** Foundation complete, ready for feature development
**Documentation:** See `PROJECT_STATUS.md` and `DEVELOPMENT_LOG.md` in web app directory

---

## iOS Version (Legacy - Not Currently Active)

The Xcode project needs the new files added. Here's how:

### Option 1: Add Files Manually in Xcode (Recommended)

1. **Close Xcode** if it's showing the error
2. **Open the project** again: `/Users/jadenraats/Code Projects/FloorQuote-Code/FloorQuote/FloorQuote.xcodeproj`
3. **Add the new files** to the project:
   - Right-click on "FloorQuote" in the project navigator
   - Select "Add Files to FloorQuote..."
   - Navigate to and add these folders:
     - `FloorQuote/Sources/DesignSystem/`
     - `FloorQuote/Sources/Components/`
   - Make sure "Copy items if needed" is UNCHECKED
   - Make sure "Create groups" is selected
   - Click "Add"

### Option 2: Use the Working Files Directly

All the new design system files are already in place:

```
FloorQuote/Sources/
├── DesignSystem/
│   └── DesignSystem.swift          ✅ Colors, Typography, Spacing, Animations, Haptics
├── Components/
│   ├── StatusPill.swift            ✅ Status badges
│   ├── JobCard.swift               ✅ Premium job cards
│   ├── PrimaryButton.swift         ✅ Animated buttons
│   └── FloatingActionButton.swift  ✅ FAB with rotation
├── Views/
│   ├── ContentView.swift           ✅ Updated with new design
│   ├── NewEstimateView.swift       ✅ Updated with new design
│   └── JobDetailView.swift         ✅ Updated with new design
```

### What You'll See When It Runs:

**Job List Screen:**
- True black (#000000) OLED background
- Horizontal filter chips (All, Estimate, Scheduled, In Progress, Complete)
- Job cards with glass morphism effect (#1C1C1E)
- Floating + button in bottom-right with gradient and rotation animation
- Empty state: "Tap + to snap your first estimate"

**New Estimate Screen:**
- AI Assistance section with sparkles icon
- Glass surface input fields
- Segmented pickers for Surface Condition & Coating Type
- Large $XX,XXX.XX price display in green monospace font
- Blue primary "Save Estimate" button with shadow and press animation
- Haptic feedback on every interaction

**Job Detail Screen:**
- Interactive status timeline (tap dots to advance status)
- Clean job info cards with dividers
- Detailed estimate breakdown
- Hero price display (56pt monospace green)
- Photo grid with color-coded type indicators (blue=before, amber=during, green=after)
- All with haptic feedback

### Design System Features:

✅ **Colors**:
- True Black: #000000
- Surface: #0A0A0A
- Glass Surface: #1C1C1E with opacity
- Primary Blue: #0A84FF
- Success Green: #30D158
- Warning Amber: #FF9F0A
- Danger Red: #FF453A

✅ **Typography**:
- SF Pro for UI
- SF Mono for pricing
- SF Pro Rounded for headers

✅ **Animations**:
- Spring animations (response: 0.35, damping: 0.75)
- Button press (scale to 0.96)
- Card tap with fade

✅ **Haptics**:
- Selection on taps
- Success on saves
- Warning/Error on issues

## Troubleshooting

If you still see the error:
1. Delete the `.xcodeproj` folder
2. Let me know and I'll create a fresh one for you

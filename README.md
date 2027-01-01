# KODA iOS (Swift + SwiftUI)

A **native Swift / SwiftUI** companion app for KODA — built as a standalone sibling project to `KODA-master-Android` (React Native / Expo).

This is **Phase 1**: every screen, navigation flow, animation, modal, drawer, and API service is implemented in clean, production-structured Swift. All screens currently run smoothly on realistic **local mock data** (`AppConfig.useMockData = true`), so you can explore the full UX, learn Swift & SwiftUI, and flip to live backend endpoints in **Phase 2**.

---

## Requirements

- **macOS** with **Xcode 15+** (Xcode 16 recommended)
- **iOS 17.0+** deployment target (uses modern `@Observable`, `NavigationStack`, `.refreshable`, `.presentationDetents`, and Swift concurrency `async/await`)
- Zero third-party package dependencies required in Phase 1

### Opening & Running

1. Copy `KODA-iOS/` to a Mac.
2. Double-click `KODA.xcodeproj` to open it in Xcode.
3. Select an iPhone simulator (e.g. iPhone 15 / 16 Pro) and press **⌘R**.

> **Optional (XcodeGen):** If you ever add/remove files and prefer regenerating the project file, run `xcodegen generate` from `KODA-iOS/` using the included `project.yml`.

---

## Project Structure

```text
KODA-iOS/
├── KODA.xcodeproj/                 # Ready-to-open Xcode project (build target only includes KODA/)
├── project.yml                     # XcodeGen specification (not bundled in build)
├── .gitignore                      # Xcode / macOS ignores
├── README.md                       # This guide (not bundled in build)
└── KODA/
    ├── App/
    │   ├── KODAApp.swift           # @main entry point, injects global @Observable stores + deep links
    │   └── RootView.swift          # Root route switcher + global Toast overlay + API error bridge
    ├── Core/
    │   ├── Config/
    │   │   └── AppConfig.swift     # Single flag: useMockData = true (Phase 1) / false (Phase 2)
    │   ├── State/
    │   │   ├── AppRouter.swift     # Screen navigation state machine (splash → onboarding → auth → main)
    │   │   ├── AuthStore.swift     # Auth/session state (mirrors AuthContext.tsx)
    │   │   ├── MeetingInvalidationStore.swift  # Dirty-flag refresh signal
    │   │   └── ToastManager.swift  # Spring-animated toast banners
    │   ├── Theme/
    │   │   ├── KodaTheme.swift     # Colors, spacing, radii, timings, typography helper
    │   │   └── Haptics.swift       # Native iOS haptic feedback wrapper
    │   └── Utilities/
    │       ├── DateUtils.swift     # Relative dates, durations, clock timestamps
    │       └── GreetingGenerator.swift  # Time-of-day contextual greeting pools
    ├── Models/
    │   ├── AuthModels.swift        # UserProfile, AuthResponse, TokenValidationResult
    │   ├── MeetingModels.swift     # Meeting, TranscriptBlock, TextRun, ActionItem, ChatMessage
    │   └── DeviceModels.swift      # KodaDevice, SignalStrength, AppIntegration
    ├── Services/
    │   ├── Storage/
    │   │   ├── KeychainService.swift   # Secure JWT token storage (upgrade from AsyncStorage)
    │   │   └── SessionStorage.swift    # Onboarding, email, verification & preference flags
    │   └── API/
    │       ├── APIError.swift          # Typed errors + FastAPI error/field parsing
    │       ├── APIEndpoint.swift       # Catalog of every REST endpoint
    │       ├── APIClient.swift         # Actor-based URLSession client (JWT + envelope unwrap + multipart)
    │       ├── AuthService.swift       # register, login, verifyToken, resendOTP, oauthLogin, validate
    │       ├── MeetingsService.swift   # list, detail, transcript, ask, patch, archive
    │       ├── DevicesService.swift    # list, activePaired, nearby, pair, reset
    │       ├── IntegrationsService.swift # getIntegrations, connectIntegration
    │       ├── RecordingsService.swift # uploadPersonalRecording (multipart/form-data)
    │       └── SocialAuthService.swift # Google / Microsoft OAuth URL builder
    ├── Data/
    │   └── MockData.swift          # Rich Phase 1 dummy data + thread-safe in-memory MockStore actor
    ├── Components/
    │   ├── Common/                 # KodaWordmark, KodaDotsLoader, KodaGeometricLoader, StatusDot,
    │   │                           # CinematicBackground, WarningModal, TranscriptPollingIndicator
    │   ├── Splash/                 # SplashRippleRings, SplashFooter
    │   ├── Navigation/             # BottomTabBar (frosted glass + floating orange mic FAB)
    │   ├── Meetings/               # DeviceStatusStrip, FilterPills (matchedGeometryEffect), MeetingCard
    │   └── Settings/               # MyDeviceSection, ConnectedAppRow, SettingsToggleRow, DeviceDiscoverySheet
    ├── Features/
    │   ├── Splash/                 # SplashView
    │   ├── Onboarding/             # OnboardingIntroView (5A), DeviceView (5B), ToolsView (5C), ReadyView (5D)
    │   ├── Auth/                   # LoginView, RegisterView, VerifyTokenView, AuthComponents
    │   ├── Main/                   # MainTabView (3-tab shell + NavigationStack)
    │   ├── Meetings/               # MeetingsHomeView
    │   ├── MeetingDetail/          # MeetingDetailView, KodaChatDrawer, MeetingOptionsMenu (Edit + ActionItems)
    │   ├── Record/                 # RecordView (simulated personal recorder studio)
    │   └── Settings/               # SettingsView
    └── Resources/
        ├── Info.plist              # App metadata, dark mode, URL scheme (koda://), mic/BLE descriptions
        └── Assets.xcassets/        # Only required images: AppIcon, onboarding 1–3, device-connect, Accent/Launch colors
```

---

## Learning Swift & SwiftUI: Android → iOS Concept Map

If you already know React Native from `KODA-master-Android`, here is how every pattern translates:

| React Native (Android) | Swift / SwiftUI (iOS) | Example in `KODA-iOS` |
|---|---|---|
| `useState` | `@State` | `MeetingsHomeView.swift` |
| `useContext` / Provider | `@Observable` + `.environment(...)` | `AuthStore.swift`, `ToastManager.swift` |
| `useEffect` / `useFocusEffect` | `.task { }` / `.onAppear { }` | `MeetingDetailView.swift` |
| `Expo Router` stack & tabs | `AppRouter` + `NavigationStack` + `BottomTabBar` | `RootView.swift`, `MainTabView.swift` |
| `Axios` instance + interceptors | `actor APIClient` + `URLSession` | `Services/API/APIClient.swift` |
| `AsyncStorage` (for JWT) | iOS `Keychain` (`Security` framework) | `Services/Storage/KeychainService.swift` |
| `AsyncStorage` (for flags) | `UserDefaults` | `Services/Storage/SessionStorage.swift` |
| `Reanimated` / `Animated.loop` | `withAnimation(.spring / .easeInOut)` + `matchedGeometryEffect` | `FilterPills.swift`, `SplashComponents.swift` |
| `PanResponder` drawer | `DragGesture` + spring detent snapping | `KodaChatDrawer.swift` |
| `BlurView` | `.ultraThinMaterial` | `BottomTabBar.swift` |
| `MaterialIcons` | Native **SF Symbols** (`Image(systemName:)`) | Across all views |
| `TypeScript interfaces` | `struct` conforming to `Codable`, `Identifiable` | `Models/*.swift` |

---

## Feature Parity & Animations

- **Splash Screen**: Dual breathing radial glow, 3 staggered expanding ripple rings, fading `KODA` wordmark, rotating geometric arc loader, cycling status messages, automatic route resolution.
- **Onboarding (5A–5D)**:
  - **5A**: Auto-advancing swipeable carousel with floating hero cards and animated capsule pagination dots.
  - **5B**: Device placement screen with ambient orange glow and skip option.
  - **5C**: Rotating `K` diamond hub with animated traveling signal dots connecting Jira, Slack, Notion, and Calendar.
  - **5D**: Pulsing wordmark + ripple rings completion screen.
- **Auth Flow**: Login, Register (with animated focus labels & field-level error slots), 6-digit OTP Verify screen with **native iOS SMS/email `.oneTimeCode` autofill**, shake animation on invalid code, 59s resend timer, and bouncing checkmark success overlay.
- **Meetings Home**: Contextual time-of-day greeting, pulsing device status strip, sliding `matchedGeometryEffect` filter pills (`All` / `Team` / `Personal`), pull-to-refresh, live/processing/done/archived cards with integration badges & pending action banners.
- **Meeting Detail & Transcript**: Scrollable meta chips with overlapping speaker avatars, interactive `KODA Intelligence` banner (opens interactive Action Items checklist sheet), live polling badge, speaker-diarized transcript with inline orange action highlights, floating pulsing `Ask KODA...` pill.
- **Ask KODA Drawer**: Spring-animated draggable bottom sheet (`closed` / `peek` / `expanded`), suggested prompt chips, typing indicator, context-aware mock Q&A replies.
- **Meeting Options Menu**: Anchored top-right spring dropdown → **Edit Meeting** sheet (with character counters) and **Archive** confirmation `WarningModal`.
- **Record Tab**: Interactive Phase 1 simulated recording studio with ripple animation and live timer.
- **Settings**: Breathing dashed empty-device card with shimmer CTA, connected device card with battery & reset modal, **Device Discovery Sheet** (radar ripples, signal strength dots, collapsing spinner button + ripple burst on pair), Connected Apps toggles, spring preference switches, Account sign-out.

---

## Phase 1 → Phase 2 Wiring Checklist

When you are ready to connect the live backend:

1. **Flip the mock flag** in `KODA/Core/Config/AppConfig.swift`:
   ```swift
   static let useMockData: Bool = false
   ```
2. **Set your API base URL**:
   Update `KODA_API_URL` in `KODA/Resources/Info.plist` (or inject via `.xcconfig` per environment).
3. **Wire Supabase OAuth (Google & Outlook)**:
   - Add the `supabase-swift` SPM package in Xcode.
   - Inject `SUPABASE_URL` & `SUPABASE_ANON_KEY` via `.xcconfig` (do **not** commit secrets).
   - Connect `ASWebAuthenticationSession` in `SocialAuthService.swift` and handle `koda://auth/callback` in `KODAApp.handleIncomingURL(_:)`.
4. **Wire Personal Audio Recording**:
   - Use `AVAudioRecorder` in `RecordView.swift` to capture `.m4a` audio data.
   - Call `RecordingsService().uploadPersonalRecording(audioData:)`.
5. **Wire Live BLE Pairing (optional)**:
   - Add a `CoreBluetooth` manager alongside `DevicesService` to discover nearby ESP32-S3 KODA devices directly.
6. **Optional Custom Font**:
   - Add `SpaceGrotesk-Regular.ttf`, `SpaceGrotesk-Medium.ttf`, `SpaceGrotesk-SemiBold.ttf`, and `SpaceGrotesk-Bold.ttf` into `KODA/Resources/Fonts/` and list them under `UIAppFonts` in `Info.plist`. `KodaFont` will automatically pick them up!

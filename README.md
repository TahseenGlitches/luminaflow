# ✨ LuminaFlow

> **Calm Clarity. Daily Flow.**

A premium, serene, and highly polished life companion app that combines task management, calendar, focus tools, habits, notes, and gentle insights into one beautifully designed sanctuary.

![LuminaFlow Banner](https://img.shields.io/badge/Flutter-3.24-blue?style=for-the-badge&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.3+-blue?style=for-the-badge&logo=dart)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platform-Android%20|%20iOS%20|%20Web%20|%20Desktop-orange?style=for-the-badge)

---

## 🌟 Features

### 🏠 Lumina Dashboard
- Time-of-day adaptive gradient backgrounds (dawn, day, dusk, night)
- Personalized greeting with user name
- Animated Flow Circle showing today's balance (tasks, habits, focus)
- Quick stats chips with streak tracking
- Daily wisdom quotes
- Quick-access action cards to all features

### ✅ Flow Tasks
- Elegant card design with glowing priority orbs (high/medium/low)
- Smart quick capture with NLP parsing: `"Submit report tomorrow urgent"` → auto-parses date and priority
- Swipe-to-complete and swipe-to-delete
- Subtask expand/collapse with progress bar
- Tab filters: All, Today, Upcoming, Done
- Search across all tasks
- Satisfying completion animations with confetti on streaks

### 📅 Horizon Calendar
- Full monthly calendar view (TableCalendar)
- Day selection with event list
- Color-coded event cards
- Add events with time picker and location
- All-day event support

### 🎯 Deep Focus
- Immersive full-screen Pomodoro timer
- Three session types: Focus, Short Break, Long Break
- Animated breathing circle with spring physics
- Pomodoro progress dots
- Session completion dialog
- Focus statistics (today's minutes, total sessions)
- Customizable timer durations

### 🌱 Bloom Habits
- Garden-inspired tracker with emoji and color customization
- Streak counter with fire animation
- 7-day completion dots per habit
- Weekly overview grid with completion rates
- Progress card with animated bar
- Dismiss to delete with confirmation

### 📝 Sanctuary Notes
- Grid and list view toggle
- Autosave (2-second debounce)
- Pinned notes (always first)
- Tag system with inline editor
- Word count display
- Focus mode (full-screen writing)
- Color-coded note cards
- Search across title and content

### 💡 Gentle Insights
- Life Balance overview with circular progress indicators
- Weekly task completion bar chart (fl_chart)
- Habit consistency linear chart with per-habit progress
- Focus time line chart (7-day trend)
- Auto-generated weekly reflection text

### 🌬️ Breathing Space
- 4 guided breathing exercises: Box Breathing, 4-7-8, Calming Breath, Energizing Breath
- Phase-by-phase animation (inhale → hold → exhale → hold)
- Countdown timer per phase
- Cycle counter with progress dots
- Immersive dark gradient background

### ⚙️ Settings
- User name personalization
- Dark/Light mode toggle
- Seed color customization (6 accent colors)
- Clarity Mode (ultra-minimal interface)
- Energy Level slider (Rest → Flow → Sprint)
- App version info

### 🎉 Onboarding
- 4-page swipe onboarding with spring-physics animations
- User name input on final page
- Progress indicators
- Animated page content

---

## 🛠 Tech Stack

| Category | Package | Version |
|----------|---------|---------|
| **State Management** | flutter_riverpod | ^2.5.1 |
| **Database** | hive_flutter | ^1.1.0 |
| **Navigation** | go_router | ^14.2.7 |
| **Animations** | flutter_animate | ^4.5.0 |
| **Charts** | fl_chart | ^0.68.0 |
| **Fonts** | google_fonts | ^6.2.1 |
| **Calendar** | table_calendar | ^3.1.2 |
| **Confetti** | confetti | ^0.7.0 |
| **Swipe Actions** | flutter_slidable | ^3.1.1 |
| **Date Utils** | intl | ^0.19.0 |
| **UUID** | uuid | ^4.5.1 |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK >= 3.3.0 (stable channel)
- Dart SDK >= 3.3.0

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/luminaflow.git
cd luminaflow

# Get dependencies
flutter pub get

# Run on desired platform
flutter run                    # Default device
flutter run -d chrome          # Web
flutter run -d android         # Android
flutter run -d ios             # iOS (macOS required)
```

### Build for Web

```bash
flutter build web --release --web-renderer canvaskit
```

The build output will be in `build/web/`. You can deploy this to any static hosting service.

---

## 🌐 Deployment

### Deploy to Vercel

#### Option 1: Automatic via GitHub Actions (Recommended)
1. Push your code to GitHub
2. In Vercel dashboard, import your GitHub repository
3. Set Framework to "Other"
4. Set Build Command: `flutter build web --release --web-renderer canvaskit`
5. Set Output Directory: `build/web`
6. Add environment variables if needed

Or use the included GitHub Actions workflow:
1. Add these GitHub Secrets:
   - `VERCEL_TOKEN` - Your Vercel API token
   - `VERCEL_ORG_ID` - Your Vercel organization ID
   - `VERCEL_PROJECT_ID` - Your Vercel project ID
2. Push to `main` branch → automatic deployment!

#### Option 2: Deploy Pre-built Build
```bash
# Build
flutter build web --release

# Install Vercel CLI
npm install -g vercel

# Deploy
cd build/web
vercel --prod
```

### Deploy to Netlify

```bash
flutter build web --release
# Drop build/web folder into Netlify
```

---

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # MaterialApp with theme
├── core/
│   ├── theme/
│   │   ├── app_colors.dart   # Full color palette
│   │   ├── app_theme.dart    # Dark + light themes
│   │   └── app_typography.dart # Playfair + Inter fonts
│   ├── constants/
│   │   └── app_constants.dart # App-wide constants & quotes
│   └── router/
│       └── app_router.dart   # GoRouter configuration
├── data/
│   ├── models/               # Task, Habit, Note, Event, Focus models
│   ├── services/
│   │   └── database_service.dart # Hive database service
│   └── repositories/         # (Reserved for future use)
├── providers/
│   ├── theme_provider.dart   # App theme & user preferences
│   ├── task_provider.dart    # Task CRUD + NLP parsing
│   ├── habit_provider.dart   # Habit CRUD + streak logic
│   └── note_provider.dart    # Notes + Events + Focus providers
├── shared/
│   └── widgets/
│       └── glass_card.dart   # GlassCard, GradientButton, Shimmer, FlowCircle
└── features/
    ├── shell/                # App shell with bottom navigation
    ├── dashboard/            # Lumina Dashboard
    ├── tasks/                # Flow Tasks + Add task sheet
    ├── focus/                # Deep Focus timer
    ├── habits/               # Bloom Habits garden
    ├── calendar/             # Horizon Calendar
    ├── notes/                # Sanctuary Notes + editor
    ├── insights/             # Gentle Insights + charts
    ├── breathing/            # Breathing Space exercises
    ├── settings/             # App settings
    └── onboarding/           # 4-page onboarding flow
```

---

## 🎨 Design System

### Color Palette
| Name | Hex | Usage |
|------|-----|-------|
| Midnight Navy | `#0A0E1A` | Background |
| Aurora Teal | `#4ECDC4` | Primary accent |
| Golden Amber | `#C9A96E` | Secondary/Notes |
| Rose Accent | `#FF6B9D` | Tertiary/Streaks |
| Sage Mist | `#89B4A0` | Habits/Breathing |
| Lavender | `#A78BFA` | Focus/Insights |

### Typography
- **Headings**: Playfair Display (elegant, premium feel)
- **Body**: Inter (clean, modern, highly readable)

### Motion Principles
- All transitions: 200-450ms with `easeOutCubic`
- Spring physics for scale animations
- Breathing animations (3-4 second ease-in-out loops)
- Staggered list item animations (60-80ms delay between items)

---

## 📱 Screenshots

> *Coming soon — run the app to see the beautiful UI!*

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

## 💫 Acknowledgments

Built with ❤️ using Flutter, Riverpod, and Hive. Designed to bring calm clarity and daily flow to your life.

---

*LuminaFlow — Calm Clarity. Daily Flow.*

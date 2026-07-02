# QuoteVerse 🌌 – Random Quote Generator

A professional-grade, production-ready Android application built with Flutter and Dart. **QuoteVerse** is an elegant, immersive random quote generator designed with clean architecture, state management (Provider), local persistence (Hive), and fluid animations. Built as part of a CodeAlpha internship submission.

---

## 🌟 Key Features

### 📌 Core Internship Requirements
* **Immediate Inspiration**: Displays a random quote as soon as the app starts.
* **Infinite Wisdom**: A dedicated "New Quote" button loads a different quote on every click.
* **Detailed Attribution**: Explicitly displays both the quote text and the author.
* **Minimalist & Clean UI**: Adheres to modern design patterns for premium UX/UI styling.

### 🚀 Production-Quality Extensions
* **Offline First**: Bundled with a local JSON database of **120+ handpicked inspirational quotes** across 8 categories. Works 100% offline, with no server dependencies.
* **Double-Tap & Button Favorites**: Save your favorite quotes to a local collection using **Hive Database** storage.
* **Category Filtering**: Explore quotes grouped into:
  * *Motivation*, *Success*, *Life*, *Happiness*, *Learning*, *Programming*, *Leadership*, and *Wisdom*.
* **Smart Search**: Search the entire quote database by text content or author name in real time.
* **Quote of the Day**: Features a deterministic daily quote that automatically updates every calendar day.
* **Reading History**: Tracks recently viewed quotes (up to 50 entries) so you never lose an inspiring quote.
* **Dynamic Sharing**: Share beautiful quote cards directly to external apps via the Android native share menu.
* **Clipboard Utility**: Fast copy-to-clipboard button with visual SnackBar confirmation.
* **Settings & Customization**:
  * Light Mode / Dark Mode / System Theme selector.
  * Clear All Favorites / Clear Reading History options with safety confirmation dialogs.
  * Local Storage compliance (zero internet-based data collection, 100% local).

---

## 🎨 Design & Interactions

* **Material Design 3**: Modern component styling, rounded cards, custom shapes, and unified padding.
* **Aesthetic Gradients**: Seamless animated backgrounds that slowly transition colors to create a calming, premium atmosphere.
* **Micro-Animations**:
  * Handcrafted **Splash Screen** with scaling, springy physics and logo shake animation.
  * Smooth fade-and-slide card transitions powered by `flutter_animate`.
  * Animated empty states for lists with zero-configuration scaling/fade-in.
  * Bottom navigation transitions and inkwell ripples.

---

## 🏗️ Architecture & Folder Structure

Built using **Clean Architecture** guidelines and **SOLID principles**. Business logic, data mapping, and UI components are strictly isolated:

```
lib/
├── main.dart                 # App initialization & provider setup
├── models/
│   └── quote_model.dart      # Immutable Quote data model
├── services/
│   ├── quote_service.dart    # JSON assets loader & filtering logic
│   └── hive_service.dart     # Hive local database management
├── providers/
│   ├── quote_provider.dart   # Quote state management
│   ├── favorites_provider.dart # Favorites management
│   ├── history_provider.dart # Recent history state
│   └── theme_provider.dart   # Light/dark theme toggle state
├── screens/
│   ├── splash_screen.dart    # Intro splash with animations
│   ├── home_screen.dart      # Dashboard (Quote card, QOTD, actions)
│   ├── categories_screen.dart # Categories grid & filtered lists
│   ├── search_screen.dart    # Live search page
│   ├── favorites_screen.dart # Saved quotes with swipe-to-delete
│   ├── history_screen.dart   # Reading history list
│   └── settings_screen.dart  # Theme toggles & data cleaning options
├── widgets/
│   ├── quote_card.dart       # Glassmorphic QuoteCard & ListTiles
│   ├── category_chip.dart    # Interactive category grid cards
│   ├── empty_state_widget.dart # Decorative placeholders
│   └── animated_gradient_background.dart # Slow shifting background
├── utils/
│   └── constants.dart        # Static app data, styles, and configs
└── theme/
    └── app_theme.dart        # Light and Dark Material 3 theme schemes
```

---

## 🛠️ Tech Stack & Packages

* **Core**: Flutter SDK & Dart
* **State Management**: `provider` (MultiProvider scheme)
* **Local Storage**: `hive` & `hive_flutter`
* **Animations**: `flutter_animate`
* **Typography**: `google_fonts` (Poppins & Inter)
* **Sharing**: `share_plus`
* **Date Handling**: `intl`

---

## 🚀 Setup & Installation

### Prerequisites
1. Install the latest stable [Flutter SDK](https://docs.flutter.dev/get-started/install).
2. Set up an Android Emulator or connect a physical developer device.

### Execution
1. Clone or download this project workspace directory.
2. Open your terminal in the root of the project:
   ```bash
   cd quote_verse
   ```
3. Fetch dependencies:
   ```bash
   flutter pub get
   ```
4. Verify analysis has no warnings or errors:
   ```bash
   flutter analyze
   ```
5. Run the application:
   ```bash
   flutter run
   ```

---

## 📝 Developer Information

* **Developer**: Nithish
* **Internship**: CodeAlpha Flutter Development Internship
* **Project**: Task 2 – Random Quote Generator (QuoteVerse)
* **License**: MIT License

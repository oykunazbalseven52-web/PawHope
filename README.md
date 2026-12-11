# PawHope

> **Small help, big paws.**

PawHope is a Flutter mobile application that connects the needs of animal
shelters with people who want to help. Users discover shelters, explore the
products they need (food, beds, care and hygiene items), build a **Support
Cart** and complete a demo support. The app then shows the social impact they
created. A **Shelter Owner Mode** lets shelter staff manage their needs and
post updates.

This project is the capstone project of the **TNC Group Mobile Application
Development training**.

> ⚠️ **Educational demo.** PawHope is a prototype for learning purposes.
> No real payment, donation or product delivery takes place. All shelters,
> prices, needs and support figures are fictional demo data.

---

## Screenshots

| Onboarding | Home | Explore | Product Detail |
|---|---|---|---|
| ![Onboarding](screenshots/01_onboarding.png) | ![Home](screenshots/02_home.png) | ![Explore](screenshots/03_explore.png) | ![Product Detail](screenshots/04_product_detail.png) |

| Shelters | Shelter Detail | Support Cart | Support Success |
|---|---|---|---|
| ![Shelters](screenshots/05_shelters.png) | ![Shelter Detail](screenshots/06_shelter_detail.png) | ![Support Cart](screenshots/07_support_cart.png) | ![Support Success](screenshots/08_support_success.png) |

| Profile & My Impact | Shelter Owner Login | Owner Dashboard | Need Editor |
|---|---|---|---|
| ![Profile](screenshots/09_profile_impact.png) | ![Owner Login](screenshots/10_owner_login.png) | ![Owner Dashboard](screenshots/11_owner_dashboard.png) | ![Need Editor](screenshots/12_need_editor.png) |

All screenshots are taken from the real application running on an Android
emulator.

---

## Features

### For supporters
- **Splash & Onboarding:** animated logo drawn with `CustomPainter`, three
  onboarding pages with slide and fade transitions.
- **Home:** time-of-day greeting, animated hero banner, Urgent Needs,
  Featured Shelters, Explore Categories and Community Impact.
- **Explore:** search, category chips, urgency / shelter filters, price
  sorting and a two-column `GridView.builder` with 22 products.
- **Product Detail:** Hero image transition, need goal / fulfilled /
  remaining amounts, animated progress bar with a preview of your
  contribution, quantity selector limited by the remaining need, dynamic total.
- **Shelters & Shelter Detail:** four fictional shelters in Cyprus with
  animal counts, active and urgent needs, support progress and news from the
  shelter.
- **Support Cart:** items grouped by shelter, quantity update, swipe to
  remove with undo, totals (items, food kg, shelters, amount), empty state.
- **Support Success:** celebration animation (hearts and paws), before/after
  need progress for every item, thank-you note from the shelter.
- **Profile & My Impact:** impact story card, statistics with count-up
  animation, monthly support chart (`CustomPainter`), achievements, support
  history, supported shelters and favorites. No fake statistics are shown
  before the first support.

### For shelter owners (demo access)
- Demo sign-in by choosing a shelter (no real account or password).
- Dashboard with support progress, needs and demo support figures.
- Add, edit and delete needs with form validation and undo.
- Mark needs as urgent.
- Post updates that appear on the shelter's public page.

### Quality
- Material Design 3 with a custom design system (colors, typography,
  spacing, components).
- Animations built only with Flutter's own APIs; reduced-motion settings are
  respected.
- Responsive layout (2 or 3 grid columns), `SafeArea` on every screen,
  semantic labels for screen readers.
- Unit and widget tests.

---

## Technologies

| Area | Used |
|---|---|
| Framework | Flutter 3.50.3 (stable), Dart 3.14.3 |
| UI | Material Design 3 (`material_ui`, the first-party Material package in the default Flutter 3.50 template) |
| State management | `ChangeNotifier` + `InheritedNotifier`, `setState` |
| Navigation | `Navigator.push` / `Navigator.pop`, named routes with route arguments, `MaterialPageRoute`, `PageRouteBuilder` |
| Lists | `GridView.builder`, `ListView.builder` |
| Data | Local JSON files (`assets/data/`) with `fromJson` / `toJson` models |
| Images & fonts | `Image.asset`, bundled Fraunces and Plus Jakarta Sans (SIL OFL) |
| Graphics | `CustomPainter` (logo, chart, progress ring, celebration) |
| Testing | `flutter_test` (unit and widget tests) |

No third-party packages, Firebase, backend, database, external API or real
payment system are used.

---

## Getting Started

### Requirements
- Flutter SDK 3.50.3 (stable) or newer, Dart 3.14.3
- Android Studio with Android SDK and an Android emulator (or an Android device)

### Install and run

```bash
git clone <repository-url>
cd PawHope
flutter pub get
flutter run
```

### Run the tests

```bash
flutter analyze
flutter test
```

---

## Project Structure

```text
assets/
  data/          categories.json, shelters.json, products.json
  images/        products/, shelters/, onboarding/, home/
  fonts/         Fraunces, Plus Jakarta Sans (OFL)
lib/
  main.dart      entry point
  app.dart       MaterialApp, theme, routes
  models/        Product, Shelter, Category, CartItem, SupportTransaction, ImpactStatistics, ShelterPost
  services/      DataService (JSON loading), ProductFilter, NeedValidator
  state/         AppState (ChangeNotifier) and AppStateScope
  routes/        route names, route arguments, custom transitions
  theme/         colors, typography, spacing, theme
  utils/         currency formatting, motion helpers, category styles
  screens/       one folder per screen
  widgets/       reusable components (buttons, cards, progress, chart, navigation)
test/            unit tests (models, services, state) and widget tests
screenshots/     screenshots used in this README
```

Detailed requirements, data models and design decisions are documented in
[PROJECT_SPEC.md](PROJECT_SPEC.md).

---

## Credits

Photos are from [Pexels](https://www.pexels.com) under the Pexels License.
Fonts are under the SIL Open Font License. Full list: [CREDITS.md](CREDITS.md).

---

## Disclaimer

PawHope is an educational demo developed for the TNC Group mobile application
development training. The shelters (Lefke Paws Shelter, Nicosia Animal Haven,
Kyrenia Rescue Center, Famagusta Animal Friends), their animals, needs, prices
and support figures are fictional. No real payment or donation is made.

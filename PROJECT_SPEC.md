# PawHope – Project Specification

> **Small help, big paws.**
>
> Version: 1.0 (Phase 0 – Planning) · Date: 2026-12-11
> Status: Draft, awaiting approval before Phase 1.
>
> This document is the single source of truth for the PawHope project. Every
> later phase must follow it. Changes to scope require explicit approval from
> the project owner and must be recorded in the Change Log at the end.

---

## 1. Project Overview

**PawHope** is a Flutter mobile application developed as the capstone project
of the TNC Group mobile application development training.

It connects the needs of animal shelters with users. Users discover shelters,
explore the products those shelters need, add them to a **Support Cart**,
and complete a **demo support transaction**. The app then shows the social
impact the user has created.

PawHope is **not** a standard e-commerce app. Its focus is social
responsibility, animal welfare and the visible impact of small contributions.

**Prototype disclaimer.** PawHope is an educational prototype.

- No real payment, donation or product delivery takes place.
- All shelters, prices, needs and starting support figures are fictional demo
  data.
- The app states this clearly on the Shelters screen, the Support Cart, the
  Support Success screen and the Profile screen.

| Item | Value |
|---|---|
| Project name | PawHope |
| Package name | `pawhope` |
| Slogan | Small help, big paws. |
| Platform | Android (primary test target), iOS-compatible code |
| Framework | Flutter (stable channel), Dart, Material Design 3 |
| Data source | Local JSON files in `assets/data/` |
| Backend | None |
| Language of code, UI and docs | English |

---

## 2. Project Objectives

### 2.1 Primary objectives

1. Fully meet the TNC Group project guideline (see Section 15).
2. Deliver a professional, portfolio-grade mobile app with Dribbble/Behance
   level visual quality.
3. Turn "shopping" into "support": every interaction must express impact
   (progress toward a shelter's goal, food provided, shelters helped).

### 2.2 Learning objectives

- Widget composition with `StatelessWidget` and `StatefulWidget`.
- Navigation with `Navigator.push`, `Navigator.pop`, `MaterialPageRoute`,
  `PageRouteBuilder` and route arguments.
- JSON parsing with model classes (`fromJson` / `toJson`).
- Lists and grids with `ListView.builder` and `GridView.builder`.
- Centralized state with Flutter's own `ChangeNotifier`.
- Built-in animation APIs and `CustomPainter`.
- Unit and widget testing.

### 2.3 Success criteria

- All 9 screen groups work end to end on an Android emulator.
- All calculations (price, quantity, food weight, progress, impact) are
  consistent and covered by unit tests.
- `flutter analyze` reports no issues; `flutter test` passes.
- No third-party Dart/Flutter packages besides the SDK defaults.
- Public GitHub repository with README and real screenshots (after approval).

### 2.4 Out of scope

- Real payments, donations, accounts, login or authentication.
- Backend, database, Firebase, remote APIs, push notifications.
- Persistent storage across app restarts (session-only state is enough for
  version 1).
- Localization into other languages.
- Store publication (App Store / Google Play).

---

## 3. Technical Requirements

### 3.1 Mandatory technologies

| Requirement | How PawHope uses it |
|---|---|
| Flutter SDK, Dart | Stable channel; exact versions recorded in README after Phase 1 |
| Material Design 3 | `ThemeData(useMaterial3: true)` with a custom `ColorScheme` |
| StatelessWidget / StatefulWidget | Cards, sections (stateless); screens with local UI state (stateful) |
| Navigator.push / Navigator.pop | All detail screens, success screen, back actions |
| Route arguments | `Navigator.pushNamed(context, AppRoutes.productDetail, arguments: productId)` read in `onGenerateRoute` |
| MaterialPageRoute | Default route type built in `onGenerateRoute` |
| PageRouteBuilder | Custom fade/slide transitions (splash → onboarding, cart → success) |
| GridView.builder | Explore product grid (2 columns) |
| ListView.builder | Horizontal shelter carousels, cart list, support history, shelter product lists |
| JSON models + fromJson/toJson | `Product`, `Shelter`, `Category`, `CartItem`, `SupportTransaction` |
| Image.asset | All images are local assets |
| Search and filtering | Explore screen: text search, category, urgency, shelter filters, price sort |
| Cart simulation | Support Cart with add, update, remove, grouping and totals |
| State updates | `ChangeNotifier` + `setState` |
| Modular folder structure | Section 11 |

### 3.2 Constraints

- **No third-party packages.** `pubspec.yaml` may only contain `flutter`,
  `flutter_test`, `flutter_lints` and `cupertino_icons` (the defaults created by
  `flutter create`). No `provider`, `google_fonts`, `lottie`, `fl_chart`, etc.
- **No Firebase, no backend, no database, no external API.**
- **No real payment system.**
- **Local JSON only.** Loaded with `rootBundle.loadString` and `jsonDecode`
  from `dart:convert`.
- **State management:** `ChangeNotifier`, `ValueNotifier`, `InheritedNotifier`
  and `setState` only.
- **Readable code:** a software engineering student must be able to explain
  every file. No code generation, no dependency injection frameworks, no
  multi-layer clean architecture.
- **Language:** all source code, identifiers, UI text and technical docs are in
  English.

### 3.3 Assets that are not packages

- **Fonts** are bundled as asset files (`assets/fonts/`) under the SIL Open
  Font License and declared in `pubspec.yaml`. This is not a package
  dependency.
- **Images** are stored in `assets/images/` with licenses recorded in
  `CREDITS.md`.

### 3.4 Target environment

| Item | Target |
|---|---|
| Development OS | macOS |
| IDE | Android Studio and/or VS Code |
| Test device | Android emulator (Pixel class, API 34+), plus a small-screen profile |
| Minimum Android SDK | Flutter default |
| Orientation | Portrait only |

---

## 4. UI/UX Design System

### 4.1 Design direction

Warm, premium, calm. The look of an independent animal-welfare brand, not a
marketplace. Large photography, generous whitespace, soft rounded shapes,
earthy colors, one clear call to action per screen.

Principles:

1. **Photo first.** Animals and shelters are the heroes. Images are large and
   well cropped.
2. **One accent at a time.** Primary orange is reserved for actions and
   progress. Sage green signals "fulfilled" and calm information.
3. **Impact everywhere.** Progress bars and impact numbers appear wherever a
   need is shown.
4. **Quiet surfaces.** Cards use soft shadows and no hard borders.
5. **Consistency.** Every value comes from the tokens below; no hard-coded
   colors or sizes in screens.

### 4.2 Color palette

| Token | Hex | Usage |
|---|---|---|
| `background` | `#F8F5ED` | Scaffold background |
| `primary` | `#EBA66B` | Primary buttons, active nav item, progress fill, badges |
| `secondary` | `#829B80` | Fulfilled states, success, secondary chips, impact accents |
| `accent` | `#E9D5BD` | Chip backgrounds, placeholders, progress track, dividers |
| `darkText` | `#292D2A` | Headlines, body text, dark buttons |

Derived tokens (computed in code from the palette, documented in
`lib/theme/app_colors.dart`):

| Token | Value | Usage |
|---|---|---|
| `surface` | `#FFFFFF` | Cards, bottom nav, sheets |
| `mutedText` | `darkText` at 60% opacity | Secondary text |
| `urgent` | `#D9534F`-range warm red (final value tuned for contrast) | "Urgent" tag only |
| `shadow` | `darkText` at 8% opacity | Soft card shadows |
| `primaryDeep` | darker shade of primary | Text on primary-tinted backgrounds |

**Contrast rules.** `primary` on `background` does not meet WCAG AA for small
text. Therefore:

- Text on a `primary` button uses `darkText` (contrast verified in Phase 2).
- Body text is always `darkText` or `mutedText` on light surfaces.
- Orange is never used for small body text.

### 4.3 Typography

Two bundled OFL fonts (final choice confirmed in Phase 2 after license check):

| Role | Font | Notes |
|---|---|---|
| Display / headings | Fraunces (soft serif) or similar | Warm, editorial character |
| Body / UI | Plus Jakarta Sans or Inter | Clean and readable |

Type scale (mapped onto Material 3 `TextTheme`):

| Style | Size / Weight | Usage |
|---|---|---|
| `displaySmall` | 32 / 600 | Hero banner title, success title |
| `headlineMedium` | 26 / 600 | Screen titles |
| `titleLarge` | 20 / 600 | Section titles |
| `titleMedium` | 16 / 600 | Card titles |
| `bodyLarge` | 16 / 400 | Descriptions |
| `bodyMedium` | 14 / 400 | Secondary text |
| `labelLarge` | 15 / 600 | Buttons |
| `labelSmall` | 11 / 600, +0.4 spacing | Tags (e.g. "URGENT") |

Text respects system text scaling; layouts are tested at 1.3× scale.

### 4.4 Spacing, radius and elevation

| Token | Value |
|---|---|
| Spacing scale | 4, 8, 12, 16, 20, 24, 32, 48 |
| Screen horizontal padding | 20 |
| Radius – small (chips, tags) | 12 |
| Radius – medium (buttons, inputs) | 16 |
| Radius – large (cards) | 24 |
| Radius – extra large (hero, sheets) | 32 |
| Card shadow | `BoxShadow(color: shadow, blurRadius: 24, offset: Offset(0, 8))` |

### 4.5 Iconography

Material Symbols from the Flutter SDK (`Icons.*`, rounded variants). A custom
paw mark for the logo is drawn with `CustomPainter` (no image dependency).

### 4.6 Core components (built in Phase 2)

| Component | File | Description |
|---|---|---|
| `PrimaryButton` | `widgets/buttons/primary_button.dart` | Full-width pill, primary fill, press scale animation |
| `SecondaryButton` | `widgets/buttons/secondary_button.dart` | Outlined / tonal variant |
| `CircleIconButton` | `widgets/buttons/circle_icon_button.dart` | Round button for back, favorite, quantity |
| `FavoriteButton` | `widgets/buttons/favorite_button.dart` | Animated heart (scale + color) |
| `QuantitySelector` | `widgets/quantity_selector.dart` | − / value / + with min and max limits |
| `ProductCard` | `widgets/cards/product_card.dart` | Grid card: image, urgent tag, name, shelter, price, favorite |
| `ShelterCard` | `widgets/cards/shelter_card.dart` | Large image card with stats and progress |
| `CategoryTile` | `widgets/cards/category_tile.dart` | Icon + label tile |
| `SupportProgressBar` | `widgets/progress/support_progress_bar.dart` | Animated linear progress with label |
| `ImpactRing` | `widgets/progress/impact_ring.dart` | Circular progress via `CustomPainter` |
| `UrgentTag` | `widgets/tags/urgent_tag.dart` | Small red pill |
| `SectionHeader` | `widgets/section_header.dart` | Title + optional "See all" |
| `PawBottomNavBar` | `widgets/navigation/paw_bottom_nav_bar.dart` | Custom 5-tab bar with animated indicator and cart badge |
| `EmptyState` | `widgets/empty_state.dart` | Illustration, title, message, action |
| `DemoNotice` | `widgets/demo_notice.dart` | "Demo only – no real payment or donation" banner |
| `PawLogo` | `widgets/paw_logo.dart` | Logo drawn with `CustomPainter` + wordmark |
| `StatTile` | `widgets/cards/stat_tile.dart` | Impact statistic with count-up animation |
| `MonthlySupportChart` | `widgets/charts/monthly_support_chart.dart` | Bar chart via `CustomPainter` |

### 4.7 Imagery guidelines

- **Sources:** only images with licenses that allow free use and modification,
  for example the Unsplash License or the Pexels License. Each file is listed
  in `CREDITS.md` with author, source URL and license.
- **Consistency:** natural light, warm tones, similar crop ratios. Product
  photos on light, neutral backgrounds where possible.
- **Format and size:** JPEG or WebP, long edge max 1200 px, target under
  250 KB per file.
- **Ratios:** product 1:1, shelter card 4:3, shelter cover 16:10,
  onboarding 3:4, hero 16:9.
- **Naming:** `snake_case`, e.g. `assets/images/products/dog_food_adult.jpg`.
- **Decoding:** `Image.asset` with `cacheWidth` set for grid images to limit
  memory use.
- **Fallback:** an `errorBuilder` shows an `accent` placeholder with a paw icon.

### 4.8 Responsive layout rules

- All screens use `SafeArea`.
- Width breakpoints via `MediaQuery.sizeOf(context)`:
  - compact `< 360` dp: smaller paddings, hero height reduced.
  - normal `360–599` dp: default.
  - wide `>= 600` dp: product grid switches from 2 to 3 columns, content
    max width 600 dp and centered.
- Card heights are derived from width (`AspectRatio`), not fixed numbers.
- Long text uses `maxLines` + `TextOverflow.ellipsis`.
- No horizontal overflow at 320 dp width or at 1.3× text scale.

---

## 5. Screen Specifications

### 5.1 Splash Screen (`SplashScreen`)

- Background color `background`.
- `PawLogo` animates in: scale (0.6 → 1.0) + fade, paw pads appear one after
  another (staggered `AnimationController` intervals), then the wordmark
  "PawHope" and slogan fade in.
- Total duration ~1.8 s, then `PageRouteBuilder` fade transition to
  onboarding.
- With reduced motion, the logo shows immediately and navigation happens after
  a short pause.

### 5.2 Onboarding (`OnboardingScreen`)

Three pages in a `PageView`:

| # | Title | Message (draft) | Image |
|---|---|---|---|
| 1 | Discover Shelters | Meet local shelters and the animals waiting for a second chance. | Dog portrait |
| 2 | Support Their Needs | Choose the food, beds and care items shelters need most. | Cat with blanket / bowl |
| 3 | Make a Difference | Track your impact and see how small help adds up. | Dog and cat together |

- Large image in a rounded container, title, description.
- Animated page indicator (`AnimatedContainer` width change).
- Text slides and fades in on page change (`SlideTransition` +
  `FadeTransition`).
- "Skip" (top right) on pages 1–2; "Next" button; "Get Started" on page 3.
- "Get Started" replaces the route with the main shell
  (`Navigator.pushReplacement`), so the back button does not return to
  onboarding.

### 5.3 Main Shell (`MainShell`)

- Hosts the 5 tabs in an `IndexedStack`, so each tab keeps its scroll position
  and local state.
- `PawBottomNavBar` (Section 4.6): Home, Explore, Shelters, Cart, Profile.
- Active tab: animated pill indicator + icon/label color change.
- Cart icon shows an animated badge with the total item count (hidden at 0).
- Other screens can switch tabs (e.g. "View My Impact" opens Profile) via
  `AppState.selectTab(int)`.

### 5.4 Home Screen (`HomeScreen`)

Vertical scroll (`CustomScrollView` with slivers):

1. **Header:** `PawLogo` (small) and greeting "Hello, friend 👋"-style welcome
   text with a short subtitle. (Final copy without emoji if it hurts the
   design.)
2. **Hero banner:** large rounded image with gradient overlay and title
   "Every paw deserves a chance.", subtitle, and "Explore Needs" button (opens
   Explore tab).
3. **Urgent Needs:** horizontal `ListView.builder` of urgent products with
   progress bars. Tap → Product Detail.
4. **Featured Shelters:** horizontal `ListView.builder` of shelter cards with
   animated progress. Tap → Shelter Detail.
5. **Explore Categories:** 5 category tiles. Tap → Explore tab with that
   category pre-selected.
6. **Community Impact:** summary of overall demo progress across all shelters
   (e.g. "72% of food needs covered", "4 shelters", "X animals cared for").
   These are aggregate *shelter* figures from demo data, clearly not the
   user's personal stats.

### 5.5 Explore Screen (`ExploreScreen`)

- Title and search bar (`TextField`, searches product name, description and
  shelter name, case-insensitive).
- Horizontal category chips ("All" + 5 categories).
- Filter button opens a bottom sheet with:
  - Urgency: All / Urgent only.
  - Shelter: All / each shelter.
  - Sort: Default, Price low → high, Price high → low.
- Active filter count shown on the filter button; "Clear" resets all.
- Result count text ("18 items").
- `GridView.builder`, 2 columns (3 on wide screens) of `ProductCard`.
- Card: image (Hero), urgent tag, favorite button, name, shelter name, price.
- Empty result → `EmptyState` with "Clear filters".
- Cards fade and slide in with a small stagger on first build.
- Tap → Product Detail with route arguments.

### 5.6 Product Detail Screen (`ProductDetailScreen`)

Receives `productId` via route arguments.

- Large image with `Hero` from the card; back and favorite buttons on top.
- Name, category chip, urgent tag.
- Description.
- Unit price and unit size (e.g. "₺450 · 5 kg bag").
- Shelter row (tap → Shelter Detail).
- **Need progress block:**
  - Goal: e.g. 100 kg
  - Fulfilled: 65 kg
  - Remaining: 35 kg
  - Animated `SupportProgressBar` (65%).
  - "Your contribution" preview: the bar shows a lighter segment for the
    selected quantity (e.g. +10 kg).
- `QuantitySelector`: min 1, max = units still needed (Section 7.3).
- Dynamic total: "2 × 5 kg = 10 kg · ₺900".
- At the limit, the + button is disabled and a helper text says
  "That covers the remaining need for this item."
- Fully fulfilled product: button disabled, message "This need is fully met –
  thank you!".
- Bottom bar: total price + "Add to Support Cart" `PrimaryButton`.
- On add: button morphs into a check icon (`AnimatedSwitcher`), cart badge
  bumps, `SnackBar` with "View cart" action.

### 5.7 Shelters Screen (`SheltersScreen`)

- Title + `DemoNotice`: "These shelters are fictional and created for demo
  purposes only."
- `ListView.builder` of `ShelterCard`:
  - Image, name, location (region, Cyprus).
  - Animal count (dogs + cats).
  - Active need count.
  - Urgent indicator if any open urgent need exists.
  - Support goal progress (animated).
- Tap → Shelter Detail.

### 5.8 Shelter Detail Screen (`ShelterDetailScreen`)

Receives `shelterId` via route arguments.

- `SliverAppBar` with large cover image (Hero from card), collapsing title.
- Location, description, "Fictional demo shelter" tag.
- Stats row: dogs, cats, active needs, fulfilled needs.
- Overall support progress (`ImpactRing` or bar).
- **Urgent support needed:** horizontal list of urgent open products.
- **All needs:** `ListView.builder` of this shelter's products, each with a
  small progress bar. Tap → Product Detail.

### 5.9 Support Cart Screen (`SupportCartScreen`)

- Title "Support Cart" + item count.
- Empty state: illustration, "Your support cart is empty", "Explore needs"
  button.
- Items **grouped by shelter**: group header (shelter name, subtotal),
  then item rows: image, name, unit, `QuantitySelector`, line total, remove
  (swipe with `Dismissible` + remove icon).
- Summary card:
  - Total items
  - Total food weight (kg)
  - Shelters supported
  - Total support amount
- `DemoNotice`: "No real payment is made. This is a demo support."
- "Complete Support" `PrimaryButton` → confirmation dialog → creates
  `SupportTransaction` → Success screen.

### 5.10 Support Success Screen (`SupportSuccessScreen`)

Receives `transactionId` via route arguments.

- Title "You made a difference!".
- Celebration: floating hearts and paws drawn with `CustomPainter`, driven by
  one `AnimationController` (particles rise and fade). Plays once.
- Summary: shelters supported, product list, total amount, food provided (kg).
- Disclaimer: "This was a demo. No real donation was made."
- Buttons: "Return Home" (pops to shell, Home tab), "View My Impact" (pops to
  shell, Profile tab).
- Back gesture behaves like "Return Home" (cart is already cleared).

### 5.11 Profile & My Impact Screen (`ProfileScreen`)

- Header: avatar placeholder, name "PawHope Supporter", member-since text.
- **If no completed transactions:** empty impact state ("Your impact starts
  with your first support") + "Explore needs" button. No fake stats.
- **If transactions exist:**
  - Stats grid (count-up animation): Total Support Amount, Food Provided (kg),
    Shelters Supported, Total Items Donated, Completed Support Transactions.
  - **Monthly support chart:** last 6 months, bars from real transactions only
    (`CustomPainter`).
  - **Achievements:** badges unlocked from real stats (Section 7.8). Locked
    badges shown greyed out with their requirement.
  - **Supported shelters:** horizontal list.
  - **Support history:** `ListView.builder` of transactions (date, shelters,
    items, amount); tap expands details.
- **Favorites:** list of favorite products (shown even without transactions).
- `DemoNotice` at the bottom.

### 5.12 Shelter Owner Mode (added in v1.2)

Demo role switch for shelter staff. There is **no real authentication** (out of
scope); the UI says "Demo access – no real account".

- **Entry:** Profile header button "Shelter owner? Sign in".
- **ShelterOwnerLoginScreen** (`/owner/login`): pick one of the 4 shelters
  (cards), "Continue as <shelter> (demo)". Sets `AppState.ownerShelterId`.
- **OwnerDashboardScreen** (`/owner`): header with shelter cover + "Sign out";
  stats (active needs, urgent needs, fulfilled needs, demo supports received,
  amount received, food received); overall progress ring; list of the shelter's
  needs with edit actions; "Add need" FAB; "Post an update" composer; recent
  posts list.
- **NeedEditorScreen** (`/owner/need`, args: optional productId): form with
  name, category, description, unit (kg / pcs / L), unit amount, unit label,
  price (₺), goal amount, urgent switch. Validation: required fields, numbers
  > 0, goal must be a multiple of unit amount and ≥ already fulfilled amount.
  New needs get id `prd_custom_<n>` and the category's default image.
  Delete with confirmation.
- **Shelter updates:** owner posts (text, date) are shown on Shelter Detail
  under "News from the shelter".
- All owner changes are session-only and live in `AppState`; supporter screens
  update immediately.

---

## 6. User Flow

### 6.1 First launch

```
Splash ──(auto)──► Onboarding 1 ─► 2 ─► 3 ──(Get Started)──► Main Shell (Home)
                        └─────────(Skip)──────────────────────┘
```

Session-only state means onboarding shows on every cold start. This is
acceptable for the prototype.

### 6.2 Core support flow

```
Home / Explore / Shelter Detail
        │ tap product
        ▼
Product Detail ── choose quantity ── Add to Support Cart
        │
        ▼ (Cart tab / "View cart")
Support Cart ── adjust / remove ── Complete Support ── confirm
        │
        ▼
Support Success ──► Return Home  (Home tab)
                └─► View My Impact (Profile tab, stats updated)
```

### 6.3 Navigation map

| From | To | Method | Data passed |
|---|---|---|---|
| Splash | Onboarding | `pushReplacement` + `PageRouteBuilder` (fade) | – |
| Onboarding | MainShell | `pushReplacement` + `PageRouteBuilder` | – |
| Home / Explore / Shelter Detail | Product Detail | `pushNamed` → `MaterialPageRoute` | `productId` (String) |
| Home / Shelters / Product Detail | Shelter Detail | `pushNamed` → `MaterialPageRoute` | `shelterId` (String) |
| Cart | Support Success | `pushNamed` → `PageRouteBuilder` (scale + fade) | `transactionId` (String) |
| Any detail | Previous | `Navigator.pop` | – |
| Success | Shell (tab) | `popUntil(isFirst)` + `selectTab` | – |
| Home category tile | Explore tab | `AppState.selectTab` + `exploreCategory` | `categoryId` |

---

## 7. Functional Requirements

IDs are used in the test plan and compliance matrix.

### 7.1 Data loading

- **FR-01** On startup, load `categories.json`, `shelters.json` and
  `products.json` from `assets/data/` via `DataService`.
- **FR-02** Parse into model objects with `fromJson`.
- **FR-03** Validate references: every `product.shelterId` and
  `product.categoryId` must exist. Invalid entries are skipped and logged in
  debug mode.
- **FR-04** While loading, show the splash; on failure, show an error state
  with "Retry".

### 7.2 Search, filter and sort

- **FR-05** Text search over product name, description and shelter name,
  case-insensitive, trimmed.
- **FR-06** Category filter (single select, "All" default).
- **FR-07** Urgency filter (All / Urgent only). "Urgent" means
  `isUrgent == true` and remaining need > 0.
- **FR-08** Shelter filter (single select).
- **FR-09** Sort by price ascending / descending; default order is urgent
  first, then by name.
- **FR-10** All filters combine with AND logic. The filtering function is a
  pure function (`ProductFilter.apply`) so it can be unit tested.

### 7.3 Need and quantity rules

Each product has a need measured in its own unit (kg, pcs, L):

- `goalAmount` – total amount the shelter needs (e.g. 100 kg).
- `fulfilledAmount` – amount already covered (starting demo value + completed
  demo supports in this session).
- `unitAmount` – amount per item (e.g. a 5 kg bag).
- `remainingAmount = goalAmount − fulfilledAmount` (never below 0).
- `remainingUnits = remainingAmount ~/ unitAmount`.

Rules:

- **FR-11** Demo data guarantees `goalAmount` and `fulfilledAmount` are
  multiples of `unitAmount` (checked by a unit test), so `remainingUnits` is
  exact.
- **FR-12** Max selectable quantity on Product Detail =
  `remainingUnits − quantityAlreadyInCart`.
- **FR-13** If the max is 0 (fully met or all remaining already in the cart),
  "Add to Support Cart" is disabled with an explanation.
- **FR-14** Example: goal 100 kg, fulfilled 65 kg → remaining 35 kg; with
  5 kg bags the max is 7 bags. Choosing 2 bags shows "10 kg".

### 7.4 Support Cart

- **FR-15** Add product with quantity. If the product is already in the cart,
  increase its quantity instead of adding a new row (capped by FR-12).
- **FR-16** Update quantity in the cart (min 1, max `remainingUnits`).
- **FR-17** Remove item (button or swipe), with "Undo" in a `SnackBar`.
- **FR-18** Group items by shelter, ordered by shelter name.
- **FR-19** Totals: total items (sum of quantities), total food weight (sum of
  `quantity × unitAmount` for items in the Food & Nutrition category with unit
  `kg`), number of shelters, total amount.
- **FR-20** Cart badge shows total item count and updates instantly.
- **FR-21** Empty cart shows the empty state; "Complete Support" is hidden.

### 7.5 Demo support transaction

- **FR-22** "Complete Support" asks for confirmation in a dialog that states no
  real payment is made.
- **FR-23** On confirm, `AppState.completeSupport()`:
  1. Re-checks every item against current remaining need (clamps if needed).
  2. Creates a `SupportTransaction` (id, date, line items snapshot, totals).
  3. Adds each line's `quantity × unitAmount` to the product's
     `fulfilledAmount`.
  4. Appends the transaction to history.
  5. Clears the cart.
  6. Notifies listeners once.
- **FR-24** Navigate to Support Success with the transaction id.
- **FR-25** No network call, no payment UI, no card fields of any kind.

### 7.6 Favorites

- **FR-26** Toggle favorite from Product Card and Product Detail.
- **FR-27** Favorites persist across tabs for the session and are listed on
  Profile.

### 7.7 Impact statistics

- **FR-28** `ImpactStatistics` is **computed** from the transaction history,
  never stored separately, so it cannot get out of sync.
- **FR-29** Stats: total amount, food provided (kg), distinct shelters
  supported, total items, completed transactions.
- **FR-30** Monthly totals for the last 6 calendar months (months without
  support show 0).
- **FR-31** With zero transactions, no personal numbers are shown.

### 7.8 Achievements (derived, read-only)

| Badge | Condition |
|---|---|
| First Paw | ≥ 1 completed support |
| Food Hero | ≥ 25 kg food provided |
| Shelter Friend | Supported ≥ 2 different shelters |
| Island Guardian | Supported all 4 shelters |
| Generous Heart | ≥ 10 items in total |

### 7.9 Shelter aggregates

- **FR-32** Shelter active needs = its products with remaining > 0.
- **FR-33** Shelter fulfilled needs = its products with remaining == 0.
- **FR-34** Shelter progress = Σ(fulfilledAmount × unitPrice / unitAmount) ÷
  Σ(goalAmount × unitPrice / unitAmount), i.e. value-weighted, so different
  units can be combined.
- **FR-35** Shelter "support goal" = total value of all its needs (shown in
  currency).

### 7.10 Money handling

- **FR-36** Prices are stored as integers in the smallest currency unit
  (`priceMinor`, kuruş) to avoid floating-point errors. Display uses a small
  `CurrencyFormatter` helper (no `intl` package). Currency: Turkish lira (₺),
  as used in the fictional shelters' region.

---

## 8. Non-functional Requirements

| ID | Category | Requirement |
|---|---|---|
| NFR-01 | Performance | 60 fps scrolling on a mid-range emulator; no jank in grid/list |
| NFR-02 | Performance | Grid images decoded with `cacheWidth`; animations disposed properly |
| NFR-03 | Performance | `const` constructors wherever possible; rebuilds limited to listening widgets |
| NFR-04 | Startup | Data load + splash under ~2.5 s on emulator |
| NFR-05 | Accessibility | Tap targets ≥ 48 dp; `Semantics` labels on icon buttons, favorites, progress bars |
| NFR-06 | Accessibility | Text contrast ≥ 4.5:1 for body text; supports 1.3× text scale without overflow |
| NFR-07 | Accessibility | Reduced motion respected via `MediaQuery.disableAnimationsOf(context)` |
| NFR-08 | Responsiveness | No overflow from 320 dp to 600+ dp widths; `SafeArea` on all screens |
| NFR-09 | Code quality | `flutter analyze` clean with `flutter_lints`; consistent naming; files < ~300 lines where reasonable |
| NFR-10 | Maintainability | No hard-coded colors/sizes in screens; tokens in `lib/theme/` |
| NFR-11 | Reliability | Malformed JSON entries do not crash the app |
| NFR-12 | Honesty | Demo nature stated on Shelters, Cart, Success and Profile screens |
| NFR-13 | Licensing | Every image and font listed in `CREDITS.md` with license |
| NFR-14 | Privacy | No personal data collected; no network access required |
| NFR-15 | Explainability | Code understandable by a software engineering student; comments on non-obvious logic |

---

## 9. Data Models

All models live in `lib/models/`. Models are immutable (`final` fields).
Values that change during the session (fulfilled amount, cart, history) are
managed by `AppState`.

### 9.1 Category

```dart
class Category {
  final String id;        // "food", "shelter", "health", "toys", "hygiene"
  final String name;      // "Food & Nutrition"
  final String iconName;  // maps to an IconData in CategoryIcons helper
  final String colorHex;  // tile tint, from the palette

  factory Category.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

| id | name |
|---|---|
| `food` | Food & Nutrition |
| `shelter` | Shelter & Comfort |
| `health` | Health & Care |
| `toys` | Toys & Enrichment |
| `hygiene` | Hygiene & Essentials |

### 9.2 Shelter

```dart
class Shelter {
  final String id;            // "shl_lefke"
  final String name;          // "Lefke Paws Shelter"
  final String city;          // "Lefke"
  final String region;        // "Cyprus"
  final String description;
  final String imagePath;     // card image, 4:3
  final String coverImagePath;// detail cover, 16:10
  final int dogCount;
  final int catCount;
  final int foundedYear;
  final bool isFictional;     // always true in demo data

  int get animalCount => dogCount + catCount;

  factory Shelter.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

Demo shelters:

| id | Name | City | Dogs | Cats |
|---|---|---|---|---|
| `shl_lefke` | Lefke Paws Shelter | Lefke | 48 | 22 |
| `shl_nicosia` | Nicosia Animal Haven | Nicosia | 65 | 40 |
| `shl_kyrenia` | Kyrenia Rescue Center | Kyrenia | 37 | 31 |
| `shl_famagusta` | Famagusta Animal Friends | Famagusta | 52 | 18 |

All names, numbers and descriptions are fictional.

### 9.3 Product

```dart
class Product {
  final String id;             // "prd_001"
  final String name;           // "Adult Dog Food"
  final String categoryId;     // -> Category.id
  final String shelterId;      // -> Shelter.id
  final String description;
  final String imagePath;
  final int priceMinor;        // price per item in kuruş (45000 = ₺450.00)
  final double unitAmount;     // amount per item, e.g. 5
  final String unit;           // "kg", "pcs", "L"
  final String unitLabel;      // "5 kg bag"
  final double goalAmount;     // total need, e.g. 100
  final double initialFulfilledAmount; // demo start value, e.g. 65
  final bool isUrgent;
  final List<String> animalTypes; // ["dog"], ["cat"], ["dog","cat"]

  factory Product.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

Current fulfilled amount = `initialFulfilledAmount` + amount from completed
demo supports (held in `AppState`). Helper methods in `AppState`:
`fulfilledAmountOf(product)`, `remainingAmountOf(product)`,
`remainingUnitsOf(product)`, `progressOf(product)`.

Example JSON:

```json
{
  "id": "prd_001",
  "name": "Adult Dog Food",
  "categoryId": "food",
  "shelterId": "shl_lefke",
  "description": "Balanced dry food for adult dogs, rich in protein.",
  "imagePath": "assets/images/products/dog_food_adult.jpg",
  "priceMinor": 45000,
  "unitAmount": 5,
  "unit": "kg",
  "unitLabel": "5 kg bag",
  "goalAmount": 100,
  "initialFulfilledAmount": 65,
  "isUrgent": true,
  "animalTypes": ["dog"]
}
```

### 9.4 Planned demo products (22)

Prices are fictional. Final values are set in Phase 4; amounts respect FR-11.

| id | Name | Category | Shelter | Unit | Goal | Fulfilled | Urgent |
|---|---|---|---|---|---|---|---|
| prd_001 | Adult Dog Food | food | Lefke | 5 kg bag | 100 kg | 65 kg | yes |
| prd_002 | Puppy Food | food | Nicosia | 3 kg bag | 60 kg | 24 kg | yes |
| prd_003 | Cat Food | food | Kyrenia | 2 kg bag | 50 kg | 30 kg | no |
| prd_004 | Kitten Food | food | Famagusta | 1 kg bag | 30 kg | 12 kg | yes |
| prd_005 | Wet Dog Food Pack | food | Nicosia | 2 kg pack | 40 kg | 26 kg | no |
| prd_006 | Senior Dog Food | food | Kyrenia | 4 kg bag | 48 kg | 20 kg | no |
| prd_007 | Warm Blanket | shelter | Lefke | 1 pcs | 40 pcs | 18 pcs | yes |
| prd_008 | Comfort Bed | shelter | Nicosia | 1 pcs | 25 pcs | 9 pcs | no |
| prd_009 | Cat Scratching Post | shelter | Famagusta | 1 pcs | 10 pcs | 3 pcs | no |
| prd_010 | Travel Carrier | shelter | Kyrenia | 1 pcs | 12 pcs | 7 pcs | no |
| prd_011 | Water Bowl | shelter | Famagusta | 1 pcs | 30 pcs | 21 pcs | no |
| prd_012 | Feeding Bowl | shelter | Lefke | 1 pcs | 30 pcs | 12 pcs | no |
| prd_013 | Flea & Tick Treatment | health | Nicosia | 1 pcs | 50 pcs | 22 pcs | yes |
| prd_014 | Vitamin Supplement | health | Lefke | 1 pcs | 20 pcs | 8 pcs | no |
| prd_015 | First Aid Kit | health | Kyrenia | 1 pcs | 6 pcs | 2 pcs | yes |
| prd_016 | Deworming Tablets | health | Famagusta | 1 pcs | 40 pcs | 30 pcs | no |
| prd_017 | Play Kit | toys | Lefke | 1 pcs | 15 pcs | 5 pcs | no |
| prd_018 | Chew Toy Set | toys | Nicosia | 1 pcs | 20 pcs | 14 pcs | no |
| prd_019 | Cat Teaser Wand | toys | Kyrenia | 1 pcs | 15 pcs | 6 pcs | no |
| prd_020 | Cat Litter | hygiene | Famagusta | 10 L bag | 200 L | 90 L | yes |
| prd_021 | Cleaning Supplies | hygiene | Nicosia | 1 pcs | 25 pcs | 10 pcs | no |
| prd_022 | Pet Shampoo | hygiene | Lefke | 1 pcs | 20 pcs | 11 pcs | no |

### 9.5 CartItem

```dart
class CartItem {
  final String productId;
  final int quantity;

  CartItem copyWith({int? quantity});
  factory CartItem.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

The cart stores only `productId` + `quantity`. Price and names are looked up
from the product list, so there is one source of truth.

### 9.6 SupportTransaction

```dart
class SupportLine {
  final String productId;
  final String productName;   // snapshot for history
  final String shelterId;
  final String categoryId;
  final int quantity;
  final double unitAmount;
  final String unit;
  final int priceMinor;       // snapshot of unit price at time of support

  int get totalMinor => priceMinor * quantity;
  double get totalAmount => unitAmount * quantity;
  factory SupportLine.fromJson(...); Map<String, dynamic> toJson();
}

class SupportTransaction {
  final String id;            // "txn_<timestamp>"
  final DateTime createdAt;
  final List<SupportLine> lines;

  int get totalMinor;
  int get totalItems;
  double get foodKg;
  Set<String> get shelterIds;

  factory SupportTransaction.fromJson(...); Map<String, dynamic> toJson();
}
```

Line snapshots keep history correct even if demo data changes later.

### 9.7 ImpactStatistics

```dart
class ImpactStatistics {
  final int totalAmountMinor;
  final double foodProvidedKg;
  final int sheltersSupported;
  final int totalItems;
  final int completedTransactions;
  final Map<DateTime, int> monthlyTotalsMinor; // first day of month -> total

  bool get hasSupport => completedTransactions > 0;

  factory ImpactStatistics.fromTransactions(
      List<SupportTransaction> transactions, DateTime now);
}
```

Computed on demand; never edited directly.

### 9.8 Relationships

```
Category 1 ──── * Product * ──── 1 Shelter
                    │
CartItem * ─────────┘ (by productId)
SupportTransaction 1 ── * SupportLine ── (productId, shelterId snapshot)
ImpactStatistics  ◄── computed from all SupportTransactions
```

---

## 10. State Management Strategy

### 10.1 Approach

One central `AppState extends ChangeNotifier`, exposed to the widget tree with
a small `InheritedNotifier` called `AppStateScope`. Both are part of the
Flutter SDK. No packages.

```dart
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.notifier!;
}
```

Widgets that call `AppStateScope.of(context)` rebuild when `notifyListeners()`
is called. For very local listeners, `ListenableBuilder` is used to limit
rebuilds.

### 10.2 What lives where

| State | Owner | Mechanism |
|---|---|---|
| Products, shelters, categories (loaded data) | `AppState` | loaded once |
| Extra fulfilled amounts per product | `AppState` (`Map<String, double>`) | `ChangeNotifier` |
| Cart items | `AppState` (`List<CartItem>`) | `ChangeNotifier` |
| Favorites | `AppState` (`Set<String>`) | `ChangeNotifier` |
| Support history | `AppState` (`List<SupportTransaction>`) | `ChangeNotifier` |
| Selected tab, Explore preset category | `AppState` | `ChangeNotifier` |
| Search text, filter selections | `ExploreScreen` | `setState` |
| Selected quantity on detail | `ProductDetailScreen` | `setState` |
| Onboarding page index | `OnboardingScreen` | `setState` / `PageController` |
| Animation controllers | Individual `StatefulWidget`s | `TickerProviderStateMixin` |

### 10.3 AppState API (planned)

```dart
// Data
List<Product> get products; List<Shelter> get shelters; List<Category> get categories;
Product productById(String id); Shelter shelterById(String id);
List<Product> productsOfShelter(String shelterId);

// Needs
double fulfilledAmountOf(Product p); double remainingAmountOf(Product p);
int remainingUnitsOf(Product p); double progressOf(Product p);
int maxAddableUnits(Product p);     // remainingUnits - quantity in cart
double shelterProgress(String shelterId);

// Cart
List<CartItem> get cartItems; int get cartItemCount;
void addToCart(String productId, int quantity);
void updateQuantity(String productId, int quantity);
void removeFromCart(String productId);
int get cartTotalMinor; double get cartFoodKg; int get cartShelterCount;
Map<Shelter, List<CartItem>> get cartGroupedByShelter;

// Favorites
bool isFavorite(String productId); void toggleFavorite(String productId);

// Support
SupportTransaction completeSupport();
List<SupportTransaction> get transactions;
ImpactStatistics get impact;

// Navigation helpers
int get selectedTab; void selectTab(int index);
void openExploreWithCategory(String categoryId);
```

### 10.4 Consistency rules

- All mutations go through `AppState` methods. Lists are exposed as
  `List.unmodifiable`.
- Quantity limits are enforced inside `AppState`, not only in the UI.
- Totals are computed getters, never stored copies.
- `completeSupport()` performs all updates, then calls `notifyListeners()`
  exactly once.
- State lives for the app session (no persistence in version 1). `toJson`
  methods are ready for a later `shared_preferences`-free file persistence if
  ever needed, but that is out of scope.

---

## 11. Project Architecture

### 11.1 Layering (kept simple)

```
screens/  ──uses──►  widgets/
   │                    │
   └──── reads/writes ──┴──► state/ (AppState)
                                │
                                ├──► services/ (DataService: JSON → models)
                                └──► models/
theme/  ◄── used by screens and widgets
```

Three responsibilities only: **UI** (screens, widgets), **state** (AppState),
**data** (models, DataService). No repositories, use cases or DI containers.

### 11.2 Folder structure

The Flutter project is created directly in the current `PawHope/` folder
(project name `pawhope`).

```text
PawHope/
├── assets/
│   ├── images/
│   │   ├── products/
│   │   ├── shelters/
│   │   ├── onboarding/
│   │   └── home/                 # hero banner (small addition)
│   ├── fonts/                    # bundled OFL fonts (small addition)
│   └── data/
│       ├── categories.json       # small addition: Category model data
│       ├── products.json
│       └── shelters.json
├── lib/
│   ├── main.dart                 # runApp, loads data, AppStateScope
│   ├── app.dart                  # MaterialApp, theme, routes
│   ├── models/
│   │   ├── category.dart
│   │   ├── shelter.dart
│   │   ├── product.dart
│   │   ├── cart_item.dart
│   │   ├── support_transaction.dart
│   │   └── impact_statistics.dart
│   ├── services/
│   │   ├── data_service.dart     # rootBundle + jsonDecode
│   │   └── product_filter.dart   # pure search/filter/sort logic
│   ├── state/
│   │   ├── app_state.dart
│   │   └── app_state_scope.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   ├── app_spacing.dart      # spacing, radius, shadows
│   │   └── app_theme.dart
│   ├── routes/
│   │   ├── app_routes.dart       # route names + onGenerateRoute
│   │   └── transitions.dart      # PageRouteBuilder helpers
│   ├── utils/
│   │   ├── currency_formatter.dart
│   │   └── motion.dart           # reduced-motion helper, durations, curves
│   ├── screens/
│   │   ├── splash/
│   │   ├── onboarding/
│   │   ├── shell/
│   │   ├── home/
│   │   ├── explore/
│   │   ├── product_detail/
│   │   ├── shelters/
│   │   ├── shelter_detail/
│   │   ├── cart/
│   │   ├── success/
│   │   └── profile/
│   └── widgets/
│       ├── buttons/
│       ├── cards/
│       ├── progress/
│       ├── charts/
│       ├── navigation/
│       ├── tags/
│       └── (shared single-file widgets)
├── test/
│   ├── models/
│   ├── services/
│   ├── state/
│   └── widgets/
├── screenshots/
├── pubspec.yaml
├── PROJECT_SPEC.md
├── CREDITS.md
├── README.md
└── .gitignore
```

Deviations from the suggested structure (all small): `routes/`, `utils/`,
`assets/fonts/`, `assets/images/home/`, `categories.json`. Each keeps a single
clear responsibility.

### 11.3 Routing

- `MaterialApp(onGenerateRoute: AppRoutes.onGenerateRoute, initialRoute: '/')`.
- Route names: `/` (splash), `/onboarding`, `/home` (shell),
  `/product` (arg: productId), `/shelter` (arg: shelterId),
  `/success` (arg: transactionId).
- `onGenerateRoute` reads `settings.arguments`, validates type, and returns a
  `MaterialPageRoute` (or a `PageRouteBuilder` for custom transitions). An
  unknown route or bad argument shows a simple "Not found" screen.

---

## 12. Animation Strategy

### 12.1 Principles

- Purposeful, short and smooth: 150–400 ms for UI feedback, up to ~1.8 s only
  for splash and celebration.
- Standard curves: `Curves.easeOutCubic` (enter), `Curves.easeInCubic` (exit),
  `Curves.elasticOut` sparingly (favorite heart pop).
- Central constants in `utils/motion.dart`
  (`Motion.fast = 150ms`, `Motion.medium = 300ms`, `Motion.slow = 600ms`).
- **Reduced motion:** `Motion.of(context)` returns `Duration.zero` (or skips
  decorative animations) when `MediaQuery.disableAnimationsOf(context)` is
  true.
- Every `AnimationController` is disposed. Decorative loops do not run
  forever; celebration plays once.
- Heavy painting is wrapped in `RepaintBoundary`.

### 12.2 Where each API is used

| Area | APIs |
|---|---|
| Splash logo | `AnimationController`, `ScaleTransition`, `FadeTransition`, staggered `Interval`s, `CustomPainter` (paw) |
| Splash → Onboarding → Shell | `PageRouteBuilder` with fade/slide |
| Onboarding | `PageView`, `SlideTransition`, `FadeTransition`, `AnimatedContainer` indicator, `AnimatedSwitcher` (Next ↔ Get Started) |
| Product cards appearing | `TweenAnimationBuilder` (opacity + offset) with index-based delay, only on first build |
| Product → Detail | `Hero` (image), `MaterialPageRoute` |
| Shelter → Detail | `Hero` (cover image) |
| Favorite button | `AnimatedSwitcher` + `ScaleTransition` heart pop |
| Add to cart | `AnimatedSwitcher` (button label → check), badge `ScaleTransition` bump |
| Progress bars | `TweenAnimationBuilder<double>` from 0 to value; animates again when value changes |
| Bottom navigation | `AnimatedContainer` pill, `AnimatedDefaultTextStyle`, icon `AnimatedScale` |
| Cart item remove | `Dismissible`, `AnimatedSize` for summary |
| Success screen | `AnimationController` + `CustomPainter` particles (hearts and paws), `ScaleTransition` title |
| Impact stats | `TweenAnimationBuilder<int>` count-up, chart bars grow via `CustomPainter` + animation value |
| Empty states | `AnimatedOpacity` |

---

## 13. Development Roadmap

Each phase ends with a Turkish summary (done / not done / problems) and waits
for approval where noted.

### Phase 0 – Project Planning ✅ (this document)

- [x] PROJECT_SPEC.md with all requirements
- [x] Screens and user flows
- [x] Data models
- [x] Design system
- [x] Task list
- [x] TNC compliance matrix
- [ ] **Owner approval** → required before Phase 1

### Phase 1 – Environment Setup

- [ ] Check `flutter --version`, `dart --version`
- [ ] Run `flutter doctor -v`, record results
- [ ] Check Android Studio, Android SDK, licenses, emulator (`flutter emulators`)
- [ ] List missing installs (ask before installing anything)
- [ ] `flutter create --project-name pawhope --org <org> --platforms android,ios .`
- [ ] Create folder structure and asset folders, register in `pubspec.yaml`
- [ ] Clean default counter app; verify `flutter run` on emulator
- [ ] Initialize local git (no push)

### Phase 2 – Design System

- [ ] `app_colors`, `app_text_styles`, `app_spacing`, `app_theme`
- [ ] Choose and bundle fonts (license check)
- [ ] Select, license-check, optimize and add images; write `CREDITS.md`
- [ ] Build components from Section 4.6
- [ ] Temporary component gallery screen for visual review (removed later)

### Phase 3 – Screen Development

- [ ] Splash, Onboarding
- [ ] Main shell + bottom navigation
- [ ] Home
- [ ] Explore
- [ ] Product Detail
- [ ] Shelters, Shelter Detail
- [ ] Support Cart
- [ ] Support Success
- [ ] Profile & My Impact

### Phase 4 – Application Logic

- [ ] JSON files (categories, 4 shelters, 22 products)
- [ ] Models with `fromJson` / `toJson`
- [ ] `DataService` + validation
- [ ] `AppState` + `AppStateScope`
- [ ] Search, filter, sort (`ProductFilter`)
- [ ] Routing with arguments
- [ ] Cart logic + limits
- [ ] Favorites
- [ ] Demo support transaction + history
- [ ] Impact statistics + achievements + monthly chart data

Note: Phases 3 and 4 overlap in practice: screens are first built with real
models and data so no throw-away mock UI is written.

### Phase 5 – Animations & Visual Polish

- [ ] All animations from Section 12
- [ ] Reduced motion support
- [ ] Responsive checks (320, 360, 411, 600+ dp; text scale 1.3)
- [ ] Visual consistency pass
- [ ] Performance pass (DevTools, `cacheWidth`, `const`, `RepaintBoundary`)

### Phase 6 – Testing

- [ ] Section 14 test plan; results recorded honestly

### Phase 7 – GitHub & Delivery

- [ ] README.md, screenshots, CREDITS.md final
- [ ] **Owner approval** → create public repository and push

---

## 14. Testing Strategy

### 14.1 Static analysis

- `flutter analyze` with `flutter_lints` → 0 issues.
- `dart format` applied.

### 14.2 Unit tests (`test/models`, `test/services`, `test/state`)

| Area | Cases |
|---|---|
| Models | `fromJson` → `toJson` round trip for every model; missing optional fields |
| Demo data integrity | All products load; ≥ 20 products; IDs unique; shelter/category references valid; goal and fulfilled are multiples of unitAmount; fulfilled ≤ goal; image paths listed in assets |
| Need math | remaining amount/units, progress, 100 kg / 65 kg / 5 kg example → max 7 |
| Filter | search (case, trim, shelter name), category, urgency, shelter, combined filters, sort asc/desc, empty results |
| Cart | add new; add same product merges quantity; cap at remaining; update; remove; empty cart totals = 0 |
| Totals | total items, total amount (integer minor units), food kg only from food/kg items, shelter count |
| Grouping | items grouped by shelter correctly |
| Support | completeSupport creates transaction, updates fulfilled amounts, clears cart, history grows; empty cart cannot complete |
| Impact | zero state; stats after 1 and 2 transactions; distinct shelters; monthly buckets; achievements |
| Currency | formatting of minor units |

### 14.3 Widget tests (`test/widgets`)

- ProductCard renders name, price, shelter, urgent tag.
- QuantitySelector respects min and max.
- Explore: typing in search reduces grid results; category chip filters.
- Product Detail: add to cart updates the cart badge.
- Cart: empty state shown when empty; remove item updates totals.
- Navigation: tap product card → detail screen shows correct product;
  back returns.
- Success: "View My Impact" opens Profile with updated stats.
- Profile: no fake stats when there are no transactions.

### 14.4 Manual tests (Android emulator)

| Test | Pass criteria |
|---|---|
| Full flow | Splash → onboarding → add 2 products from 2 shelters → complete → success → impact updated |
| Navigation state | Switch tabs: cart, filters, scroll positions kept |
| Limits | Cannot exceed remaining need from detail or cart |
| Screen sizes | Small (e.g. 320×640 dp) and large phone, tablet width: no overflow |
| Text scale | 1.3× system font size: no overflow |
| Reduced motion | Animations shortened/disabled when "Remove animations" is on |
| Performance | No visible jank in Explore grid and Home; check with DevTools performance overlay |
| Disclaimers | Demo notices visible on required screens |

### 14.5 Reporting rule

Tests are only marked as passed after they are actually run. Results (command
output summaries, device, date) go into the Phase 6 summary. Failing or
skipped tests are reported as such.

---

## 15. TNC Group Requirements Compliance Matrix

| # | TNC requirement | Implementation in PawHope | Location | Verification |
|---|---|---|---|---|
| 1 | Flutter SDK & Dart | Flutter stable project | whole project | `flutter --version` in README |
| 2 | Material Design 3 | `useMaterial3: true`, custom `ColorScheme` | `lib/theme/app_theme.dart` | code review |
| 3 | StatelessWidget | Cards, tags, section headers, buttons | `lib/widgets/` | code review |
| 4 | StatefulWidget | Explore, Product Detail, Onboarding, Splash, Shell | `lib/screens/` | code review |
| 5 | Navigator.push | Detail and success navigation | `lib/routes/`, screens | widget test |
| 6 | Navigator.pop | Back buttons, success actions | screens | widget test |
| 7 | Route arguments | `productId`, `shelterId`, `transactionId` via `settings.arguments` | `lib/routes/app_routes.dart` | widget test |
| 8 | MaterialPageRoute | Built in `onGenerateRoute` | `lib/routes/app_routes.dart` | code review |
| 9 | GridView.builder | Explore 2-column grid | `lib/screens/explore/` | widget test |
| 10 | ListView.builder | Carousels, cart, history, shelter lists | several screens | code review |
| 11 | JSON data models | 6 models | `lib/models/` | unit tests |
| 12 | fromJson / toJson | On Product, Shelter, Category, CartItem, SupportTransaction | `lib/models/` | round-trip unit tests |
| 13 | Image.asset | All images local | widgets, screens | code review |
| 14 | Search & filtering | Search, category, urgency, shelter, sort | `lib/services/product_filter.dart` | unit + widget tests |
| 15 | Cart simulation | Support Cart, demo transaction | `lib/state/app_state.dart` | unit tests |
| 16 | State updates | `ChangeNotifier`, `setState` | `lib/state/`, screens | tests |
| 17 | Modular folder structure | Section 11 | `lib/` | code review |
| 18 | No extra packages | Default dependencies only | `pubspec.yaml` | review of pubspec |
| 19 | No Firebase / backend / API | Local JSON only | `lib/services/data_service.dart` | code review |
| 20 | No real payment | Demo transaction + disclaimers | Cart, Success | manual test |
| 21 | English code, UI, docs | All files | whole project | review |
| 22 | Public GitHub repository | After owner approval | GitHub | link in delivery |
| 23 | README with name, description, Flutter version, setup, tech, features, screenshots, demo notice | `README.md` | repo root | review |
| 24 | Real screenshots | Captured from emulator | `screenshots/` | review |
| 25 | Image licenses | `CREDITS.md` | repo root | review |

---

## 16. Delivery Checklist

- [ ] App runs on Android emulator from a clean clone (`flutter pub get`,
      `flutter run`).
- [ ] `flutter analyze`: 0 issues.
- [ ] `flutter test`: all tests pass (real output recorded).
- [ ] `pubspec.yaml` contains no third-party packages.
- [ ] All 9 screen groups implemented as specified.
- [ ] ≥ 20 products, 4 fictional shelters, 5 categories in JSON.
- [ ] Demo disclaimers visible (Shelters, Cart, Success, Profile).
- [ ] All images local, optimized, licensed, listed in `CREDITS.md`.
- [ ] Fonts licensed and listed in `CREDITS.md`.
- [ ] Screenshots of real app in `screenshots/` (Splash/Onboarding, Home,
      Explore, Product Detail, Shelters, Shelter Detail, Cart, Success,
      Profile).
- [ ] README.md complete (name, slogan, description, actual Flutter/Dart
      versions, setup and run steps, technologies, features, screenshots,
      demo/educational notice, credits link).
- [ ] `.gitignore` excludes build outputs, IDE files, local config.
- [ ] No secrets, no personal data in the repository.
- [ ] Owner approval received before creating the public repo and pushing.

---

## 17. Definition of Done

### 17.1 For a task / feature

A task is done when:

1. It matches this specification (or an approved change).
2. It uses only design tokens and shared components.
3. It works on the Android emulator without errors or overflow.
4. Related unit/widget tests exist and pass, where testable.
5. `flutter analyze` has no new issues.
6. Code is formatted, readable and has comments where logic is not obvious.
7. Reduced motion and `SafeArea` are respected.

### 17.2 For a phase

A phase is done when all its checklist items are done or explicitly reported
as not done with a reason, and a Turkish summary has been given to the owner.

### 17.3 For the project

The project is done when every item in the Delivery Checklist (Section 16) is
checked, the compliance matrix (Section 15) is fully satisfied, and the owner
has approved the final delivery.

---

## Technical Risks and Open Decisions

| Risk / decision | Impact | Mitigation |
|---|---|---|
| Flutter / Android toolchain may be missing or outdated on the Mac | Blocks Phase 1 | `flutter doctor -v` first; list missing items; install only after approval |
| Finding consistent, properly licensed product photos | Visual quality, legal | Use Unsplash/Pexels license only; record every file; fallback to styled placeholders if a good photo is missing |
| No `google_fonts` package | Typography | Bundle OFL font files as assets |
| No chart package | Profile chart | `CustomPainter` bar chart |
| No `provider` package | State access | `InheritedNotifier` + `ChangeNotifier` |
| No `intl` package | Currency/date formatting | Small helper functions in `utils/` |
| Session-only state | Data lost on restart | Accepted for v1 (documented); onboarding shows every launch |
| Fractional quantities | Calculation errors | Integer minor units for money; need amounts as multiples of unit amount (tested) |
| Animation cost on low-end devices | Jank | Short durations, `RepaintBoundary`, one-shot celebration, reduced motion |
| Asset size | APK size, memory | Resize/compress images; `cacheWidth` in grids |
| Currency choice (₺) | Presentation | Proposed; can be changed before Phase 4 |

---

## Change Log

| Date | Version | Change | Approved by |
|---|---|---|---|
| 2026-12-11 | 1.0 | Initial specification (Phase 0) | owner |
| 2026-12-11 | 1.2 | Added Shelter Owner Mode (5.12) and visual polish items (parallax hero, impact story card) on owner request. | owner |
| 2026-12-11 | 1.1 | Flutter 3.50 ships Material as first-party `material_ui` package in the default template; allowed as a default dependency. Imports use `package:material_ui/material_ui.dart`. | owner |

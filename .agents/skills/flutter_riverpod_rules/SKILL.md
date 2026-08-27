---
name: Flutter Project Rules (GetX)
description: Guidelines for performance, architecture, and coding style in a GetX-based Flutter project.
---

# Flutter Project Rules (GetX)

## Performance
- Use `const` wherever possible.
- Use `final` by default. Use `late` only when required.
- Avoid unnecessary widget rebuilds.
- Use `Obx`, `GetBuilder`, or `GetX` to rebuild only required widgets.
- Prefer reactive variables (`.obs`) for UI updates and regular variables for one-time actions.
- Dispose controllers and animation controllers.

## GetX Rules
- Only use GetX for state management.
- Keep all controllers in `controllers/`.
- One controller = one responsibility.
- Strict UI & Logic Separation: The main UI file (`ui.dart`) must only contain the layout structure. Do not define state variables or logic inside UI files.
- All UI widgets must be `StatelessWidget`. Do not use `StatefulWidget` (manage state via GetX instead).
- All logic and state variables must be managed within GetX Controllers or Services.
- Extract individual UI components into separate widget files inside the `widgets/` folder.
- Architecture flow: UI -> Controller -> Repository -> API Service.
- Use `StateMixin` or regular observables for loading, success, and error handling.
- Do not call APIs directly from UI.
- Use `GetxController` consistently.
- Avoid global mutable variables.

## Project Structure
```text
lib/
  src/
    [feature_name]/ (e.g., login)
      widgets/ (UI components, e.g., login_button_widget.dart)
      model/ (State and data models)
      controller/ (GetX controllers, e.g., login_controller.dart)
      [feature_name]_screen.dart (Main screen/view)
  services/ (Global services outside src)
  utils/ (Global utilities outside src)
  core/
  routes/
```
- **Feature Modules**: Each UI screen/feature is placed in `lib/src/[feature_name]/` and must contain its own `widgets/`, `model/`, `controller/`, and `[feature_name]_screen.dart`.
- **Global Modules**: Services, utilities, and core configurations go outside `src/`, directly under `lib/`.

## Code Style
- Reusable widgets only.
- No hardcoded strings, colors, or dimensions. Use `Theme`, `AppColors`, `AppStrings`.
- Models for every API response.

## Naming Conventions
- Use `snake_case` (lowercase with underscores) for all folder and file names.
- **Folders**: Name them in lowercase (e.g., `login`).
- **Screens**: Suffix with `_screen` (e.g., `login_screen.dart`).
- **Controllers**: Suffix with `_controller` (e.g., `login_controller.dart`).
- **Widgets**: Suffix with `_widget` (e.g., `email_field_widget.dart`).

## UI & Design
- Use `cached_network_image` for loading network images.
- All screens must have a main padding of `16.0` horizontally and vertically.
- All screens must be responsive and adapt gracefully to all mobile devices (iOS/Android) and screen sizes.
- **Section Spacing Rule**: The gap between two distinct sections should always be 30. Do not rely on SectionHeader padding for this; instead, explicitly use `SizedBox(height: 24)` between sections in your column layouts. The gap between a section title (e.g., SectionHeader) and its content should always be 14, managed via `SectionHeader` bottom padding.
- **Program Detail Screen Spacing Rule**: On detailed content screens like `program_detail_screen`, the gap between major distinct sections (e.g., info cards, description, accordion outline, fees) should be exactly `30`. Use `SizedBox(height: 30)` to separate these sections for a more airy, readable layout compared to the denser home/dashboard screens (which use 24).
- **Tablet Responsiveness Rule**: When making layouts responsive for tablets (like GridViews), always use explicit screen width checks (e.g., `MediaQuery.of(context).size.width > 600`) to apply tablet-specific settings (like 4 columns). This guarantees that the original strict layout intended for mobile views (like 2 columns) remains 100% untouched and acts exactly as originally designed.
- **Toggle / Segmented Control Rule**: For all filter toggle buttons (segmented controls), use the standard design:
    - Outer container padding: `EdgeInsets.all(4)`
    - Inner selected item vertical padding: `EdgeInsets.symmetric(vertical: 10)`
    - Fully rounded corners (`BorderRadius.circular(30)`)
    - Selected background uses AppColors.primaryLight color, unselected remains transparent.
    - Prefer using the reusable `CustomSegmentedControl` widget for consistency across the app.
# UI components

The design system lives in `lib/ui/`. Screens import only the barrel:

```dart
import 'package:ai_native_starter/ui/ui.dart';
```

This catalogue is **enforced** by `test/ui/ui_catalogue_test.dart`. The build fails when:

- a file in `lib/ui/` is not exported from `lib/ui/ui.dart`
- a public class or function in `lib/ui/` has no row below
- code outside `lib/ui/` and `lib/branding/` uses a raw widget that has a project version

## Never use, always use

| Instead of | Use |
|---|---|
| `Text`, `Text.rich` | `AppText`, `AppText.rich` |
| `FilledButton`, `ElevatedButton` | `AppFilledButton` |
| `OutlinedButton` | `AppOutlinedButton` |
| `TextButton` | `AppTextButton` |
| `TextField` | `AppTextField` |
| `TextFormField` | `AppTextFormField` |
| raw `Color(0xFF...)` in features | `Brand` tokens (`lib/branding/tokens/brand.dart`) |

## Catalogue

| File | Component | Type | Use it for |
|---|---|---|---|
| `text/app_text.dart` | `AppText` | StatelessWidget | All text. Same API as `Text`; `AppText.rich` for mixed styles. |
| `buttons/app_buttons.dart` | `AppFilledButton` | StatelessWidget | Primary action. `.icon` variant and `styleFrom` for colour overrides. |
| `buttons/app_buttons.dart` | `AppOutlinedButton` | StatelessWidget | Secondary action. `.icon` variant. |
| `buttons/app_buttons.dart` | `AppTextButton` | StatelessWidget | Low-emphasis actions: links, dialog buttons. |
| `inputs/app_text_field.dart` | `AppTextField` | StatelessWidget | Free text input. |
| `inputs/app_text_field.dart` | `AppTextFormField` | StatelessWidget | Validated input inside a `Form`. |
| `inputs/copy_field.dart` | `CopyField` | StatelessWidget | Read-only value copied on tap. |
| `brand/app_logo.dart` | `AppLogo` | StatelessWidget | The app wordmark; `light: true` on dark backgrounds. |
| `feedback/error_view.dart` | `ErrorView` | StatelessWidget | Full-area error with optional "Try again". |
| `feedback/messages.dart` | `showMessage` | Function | Floating snackbar with a short message. |
| `loading/skeleton.dart` | `Skeleton` | StatefulWidget | One pulsing placeholder block. |
| `loading/skeleton.dart` | `ListSkeleton` | StatelessWidget | A list of skeleton rows while a list loads. |
| `status/pill.dart` | `Pill` | StatelessWidget | Small rounded label with optional icon. |
| `status/pill.dart` | `StatusPill` | StatelessWidget | Done / Open label. |

## Adding a component

1. Create it under the matching folder in `lib/ui/` with a `///` doc comment.
2. Export it from `lib/ui/ui.dart`.
3. Add a row to the catalogue above.
4. Run `flutter test test/ui/ui_catalogue_test.dart`.

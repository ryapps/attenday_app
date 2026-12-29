# Attenday Flutter Design System

## Purpose and scope

This is the shared visual foundation for Attenday's Flutter Owner and Employee
interfaces. The implementation lives under `lib/core/design_system/`; it does
not add routes, backend behavior, API calls, or database changes. No showcase
screen is included or registered in production navigation.

`lib/core/theme/app_theme.dart` keeps the existing `Gawen*` token names as
compatibility aliases. New Attenday work should import
`package:frontend/core/design_system/design_system.dart` and use the
`AppColors`, `AppSpacing`, `AppRadius`, `AppDimensions`, `AppBorders`,
`AppShadows`, `AppTypography`, and `AttendayTheme` APIs.

## Sources and value precedence

1. **Figma-verified values** below are taken from the Figma reference and
   screenshots supplied for the design-system task:
   [Attenday design reference](https://www.figma.com/design/q8ORXYYAcisTdl5uIkJrCq/Attenday--Copy-?node-id=37-556).
2. **Fixed implementation specifications** are the detailed token and
   component values in the task prompt.
3. When an actual visible Figma value differs from a prompt default, the
   visible value is used and the difference is recorded in the deviations
   section. Values not contradicted by the reference retain the prompt
   specification.

### Figma-verified values

- Primary brand blue `#006BFA`, pale surface `#F5F8FF`, and white surfaces.
- The spacing scale visibly uses 4, 8, 12, 16, 24, 32, and 48 px. The reference
  also shows 20 px screen horizontal padding, 16 px card padding, 24 px section
  spacing, 16 px form spacing, and an 8 px icon-to-label gap.
- The radius reference visibly uses SM 6 px, MD 10 px, LG 14 px, XL 20 px, and
  Full 999 px.
- Component examples use rounded, low-clutter buttons, fields, cards, status
  chips, and bottom navigation.

### Fixed specifications retained

- Semantic palette entries for accent, dark primary, text, feedback, disabled,
  border, and background colors.
- The full 4 px-based spacing token set, typography scale, component sizes,
  elevation/shadow values, and standard border widths.
- Primary font family: Plus Jakarta Sans.

## Tokens

### Colors

Defined in `lib/core/design_system/tokens/app_colors.dart`. Use these semantic
constants instead of widget-local color literals.

| Token | Value |
| --- | --- |
| `primary` | `#006BFA` |
| `accent` | `#00A6F5` |
| `darkPrimary` | `#002572` |
| `background` | `#FFFFFF` |
| `surface` | `#F5F8FF` |
| `border` | `#E2EAF5` |
| `textPrimary` | `#172B4D` |
| `textSecondary` | `#64748B` |
| `success` | `#16A34A` |
| `warning` | `#F59E0B` |
| `error` | `#DC2626` |
| `info` | `#0284C7` |
| `disabled` | `#CBD5E1` |

Additional semantic container/ink colors are provided for badges and feedback,
along with a shared avatar palette for legacy employee-avatar behavior.

### Spacing

Defined in `app_spacing.dart`. All values are logical Flutter pixels.

| Token | px | Token | px |
| --- | ---: | --- | ---: |
| `space0` | 0 | `space1` | 4 |
| `space2` | 8 | `space3` | 12 |
| `space4` | 16 | `space5` | 20 |
| `space6` | 24 | `space7` | 28 |
| `space8` | 32 | `space9` | 36 |
| `space10` | 40 | `space12` | 48 |
| `space14` | 56 | `space16` | 64 |
| `space20` | 80 | `space24` | 96 |

Named layout aliases include screen horizontal/top/bottom padding, section gap,
section-title gap, card standard/large/compact padding, list padding, input
padding, label spacing, helper spacing, and icon-text gap.

### Radius

Defined in `app_radius.dart`.

| Token | px | Source |
| --- | ---: | --- |
| `none` | 0 | Prompt |
| `xs` | 4 | Prompt |
| `sm` | 6 | Figma |
| `md` | 10 | Figma |
| `lg` | 14 | Figma |
| `xl` | 20 | Figma and prompt |
| `xxl` | 24 | Prompt |
| `xxxl` | 28 | Prompt |
| `full` | 999 | Figma and prompt |

### Typography

Defined in `app_typography.dart`. All styles use the locally bundled
Plus Jakarta Sans family. Headings use -0.5 px letter spacing; body and labels
use 0 px.

| Style | Size | Weight | Line height |
| --- | ---: | ---: | ---: |
| Display Large | 36 | 700 | 44 |
| Display Medium | 32 | 700 | 40 |
| Heading Large | 28 | 700 | 36 |
| Heading Medium | 24 | 700 | 32 |
| Heading Small | 20 | 700 | 28 |
| Title Large | 18 | 600 | 26 |
| Title Medium | 16 | 600 | 24 |
| Title Small | 14 | 600 | 20 |
| Body Large | 16 | 400 | 24 |
| Body Medium | 14 | 400 | 22 |
| Body Small | 12 | 400 | 18 |
| Label Large | 14 | 600 | 20 |
| Label Medium | 12 | 600 | 16 |
| Label Small | 10 | 600 | 14 |
| Button | 14 | 600 | 20 |
| Caption | 11 | 400 | 16 |

The font files are in `assets/fonts/`. They are from the
[Plus Jakarta Sans project](https://github.com/tokotype/PlusJakartaSans) and
licensed under SIL Open Font License 1.1; the accompanying license is bundled
at `assets/fonts/OFL.txt`.

### Dimensions, borders, and shadows

Defined in `app_dimensions.dart`, `app_borders.dart`, and `app_shadows.dart`.

- Buttons: 48 px standard, 56 px large, 36 px compact; 20 px icon; 8 px
  icon/label gap; 12 px radius.
- Fields: 48 px standard, 56 px large, 20 px icon; 12 px radius; 16 px
  horizontal content inset.
- Icons: 12, 16, 20, 24, 28, and 32 px.
- Avatars: 24, 32, 40, 48, 56, and 64 px.
- App bar: 56 px high, 20 px horizontal inset, 24 px leading icon, 18 px title.
- Bottom navigation: 64 px high excluding system safe area, 24 px icons, 10 px
  labels, 4 px icon/label gap, and 8 px horizontal item padding.
- Borders: standard 1 px, emphasized 1.5 px, focus 2 px. Semantic sides are
  provided for default, focused, error, and disabled states.
- Elevation 0 is empty. Elevations 1/2/3 use text-primary at 4%/8%/12%
  opacity, blur 8/16/24 px, and y-offset 2/4/8 px respectively.

### Layout and control padding

| Area | Tokenized values |
| --- | --- |
| Screen | Horizontal 20 px; top and bottom 24 px; device insets via `SafeArea` |
| Section | Vertical gap 24 px; title-to-content 12 px; horizontal 0 px |
| Card | Standard 16 px; large 20 px; compact 12 px; content gap 12 px; title-description gap 4 px |
| Buttons | Primary 20×14 px; secondary/outlined/text 16×12 px; compact 12×8 px; icon button padding 12 px |
| Inputs | Horizontal 16 px; implemented vertical 12 px to honor 48 px standard height; label gap 8 px; helper/error gap 6 px |
| Lists | Horizontal 16 px; vertical 12 px; item gap 12 px |

## Theme integration

`AttendayTheme.light` is the centralized `ThemeData` used by the app's
compatibility `AppTheme.light` getter. It configures the `ColorScheme`,
Plus Jakarta Sans text theme, app bar, filled/outlined/text buttons, input
decorations, cards, dialogs, navigation bar, checkbox, radio, switch, snackbar,
bottom sheet, popup menu, and list tile.

The shared theme remains available to old Gawen screens through aliases; new
components and screens should use Attenday names. The 48 px field standard is
kept usable with the 14 px body line-height by using a 12 px vertical inset;
the prompt's 14 px field inset would make the control taller than its specified
48 px height.

## Components

Public component exports are collected by
`lib/core/design_system/design_system.dart`.

| Category | Components |
| --- | --- |
| Buttons | `AttendayButton` primary, secondary, outlined, text, danger, loading, disabled, compact/standard/large; `AttendayIconButton` |
| Forms | `AttendayTextInput` (standard/large), `AttendayPasswordInput`, `AttendaySearchInput`, `AttendayDropdown`, `AttendayCheckbox`, `AttendayRadioGroup`, `AttendaySwitch` |
| Navigation | `AttendayAppBar`, generic `AttendayBottomNavigation`, Owner and Employee bottom navigation, `AttendayTabNavigation` |
| Surfaces | `AttendayCard` standard/large/compact, `AttendayInformationCard`, `AttendayDialog`, `AttendayBottomSheet` |
| Data | `AttendayStatusBadge`, `AttendayAvatar`, `AttendayEmployeeListItem`, `AttendayScheduleItem`, `AttendayAttendanceIndicator`, `AttendayTaskStatusIndicator` |
| Feedback | `AttendayLoading`, `AttendayEmptyState`, `AttendayErrorState`, `AttendaySuccessFeedback`, `AttendaySnackbar` |

Pass display data and callbacks into components. Data components do not fetch
data or depend on repositories. Keep domain-specific state and interaction
logic in the relevant feature's presentation layer.

### Variant and usage guidelines

- Use one primary button for the main action in a region. Use secondary or
  outlined buttons for supporting actions, text buttons for low-emphasis
  actions, and danger buttons only for destructive actions. `enabled: false`
  renders a disabled control; `isLoading: true` disables activation while
  showing progress. `fullWidth` is available for form actions.
- Choose standard, large, or compact button/input sizes from their enums rather
  than overriding widget-level dimensions. Icon buttons require an accessible
  tooltip.
- Put field labels above inputs. Use `helperText` for concise guidance and
  `errorText`/`validator` for invalid input. Password visibility remains local
  to the password component. Search exposes a clear affordance when non-empty.
- Use standard cards for grouped content, large cards for prominent grouped
  content, and compact cards for dense rows. Reserve shadows for elevated
  emphasis; the default surface is border-led and shadow-free.
- Use semantic status tones rather than selecting badge colors at call sites.
  Attendance/task components map domain statuses to labels, icons, and tones;
  callers may override presentation labels when needed.
- Owner and Employee navigation components provide presentation destinations
  and selected indices only. Route ownership and navigation behavior remain
  with the feature/router layer.
- Use `AttendayEmptyState`, `AttendayErrorState`, and
  `AttendaySuccessFeedback` for explicit states. Retry behavior is provided by
  a callback; components do not catch or conceal repository errors.
- Use `AttendayDialog.show` and `AttendayBottomSheet.show` to inherit the
  centralized shape, surface, and typography.

Example:

```dart
AttendayButton(
  label: 'Simpan',
  variant: AttendayButtonVariant.primary,
  onPressed: save,
  isLoading: isSaving,
)
```

## Showcase status

The standalone showcase screen is omitted from the current source tree. The
reusable components and tokens can be previewed by importing the design-system
barrel; no showcase route or production navigation item is added.

## Compatibility and migration

Existing `GawenPrimaryButton`, secondary/outlined/text/danger buttons and
`GawenStatusBadge` delegate to the Attenday components. Existing `GawenColors`,
`GawenSpacing`, `GawenRadius`, and `GawenTextStyles` are aliases to the
centralized tokens so current screens can migrate incrementally without
duplicating token values. New code should not add further `Gawen*` styling APIs.

## Deviations and decisions

| Topic | Fixed prompt specification | Implemented value | Reason |
| --- | --- | --- | --- |
| SM/MD/LG radius | 8/12/16 px | 6/10/14 px | The supplied Figma radius reference explicitly shows 6/10/14 px. |
| Field vertical inset | 14 px | 12 px | The Figma/control standard is 48 px; 14 px plus the 22 px body line-height exceeds that height. |
| Plus Jakarta Sans | Family requested, no asset specified | Variable font bundled locally with OFL 1.1 | Avoids runtime downloads and system-font fallback. |
| Showcase access | Separate showcase requested | Screen omitted; no route | Keeps removed development UI out of the application. |

Other prompt values are retained unless visually contradicted by the supplied
reference. No backend, API, or database behavior is included.

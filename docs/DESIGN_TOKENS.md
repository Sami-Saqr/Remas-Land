# Design Tokens — Remas Land

All visual tokens live in `lib/app/theme/` (`AppColors`, `AppThemeColors`, `AppTheme`, `AppTypography`, `AppSpacing`, `AppRadii`, `AppShadows`). **Zero raw `Color(0x...)` literals are allowed outside `lib/app/theme/`.**

- **Theme Modes**: Full **Light** (`AppTheme.light`) and **Dark** (`AppTheme.dark`) themes powered by `AppThemeColors` (`ThemeExtension`) and `AppSettingsCubit`.
- **Localization & Directionality**: **Arabic (`ar`, RTL)** default with instant switching to **English (`en`, LTR)**.
- **Reference Canvas**: `390px` mobile viewport width.

## Core Brand & Surface Colors (`AppColors`)
| Token | Hex | Usage |
| --- | --- | --- |
| `primary` / `navNavy` | `#173146` | Primary brand navy, headers, dark accents |
| `primaryDark` / `primaryDeep` | `#102536` / `#0A1926` | Deep brand gradients |
| `authGreen500` | `#012E45` | Primary redesigned CTA buttons, active chips, headings |
| `authGreen400` / `authGreen300` | `#34586A` / `#557382` | Secondary text, labels, icons |
| `authGreen200` / `authGreen100` | `#8A9FA9` / `#B0BEC5` | Subtle borders, dividers, inactive states |
| `figmaBg` | `#F5F5F5` | Light-mode screen background |
| `figmaCardBg` / `authGreen50` | `#E6EAEC` | Light-mode card & input fills |
| `figmaPriceInk` / `figmaInkDeep` | `#00131D` / `#012131` | High-contrast price & title ink |
| `darkScaffoldBg` | `#0B131E` | Dark-mode scaffold background |
| `darkSurface` / `darkSurfaceTint` | `#132234` / `#1B2E44` | Dark-mode cards, sheets, and elevated surfaces |
| `darkInkPrimary` / `darkInkSecondary` | `#F1F5F9` / `#CBD5E1` | Dark-mode primary & secondary text |

## Semantic, Status & Card Tokens (`AppColors`)
| Token | Hex | Usage |
| --- | --- | --- |
| `authForgotRed` / `error` | `#DD1C3C` / `#BA1A1A` | Validation errors, destructive icons, favorite heart |
| `dangerCrimson` / `dangerLogoutRed` | `#B71C1C` / `#D92D20` | Delete account CTA, payment failed alert, map pin, logout button |
| `dangerSoftBg` / `dangerInputBg` / `dangerSoftBorder` | `#FDF0F0` / `#FCE8E8` / `#F1B8B8` | Error banners & invalid input fills |
| `figmaSuccessGreen` / `radioSuccessGreen` | `#22C55E` / `#15803D` | Success indicators & selected language radio |
| `passwordStrongGreen` / `passwordGoodLime` | `#2E7D32` / `#65A30D` | Password strength meter bars |
| `accentAmber` / `figmaStarYellow` | `#FE932C` / `#FFC107` | Ratings, badges, promotional highlights |
| `visaCardGradientStart` / `Mid` / `End` | `#3E5C6E` / `#1A3A4E` / `#28485C` | Live Visa card preview gradient |
| `bannerDiscountGold` / `Navy` / `Amber` | `#E0A839` / `#003581` / `#EB9E12` | Cover carousel discount pill colors |

## Typography (`AppTypography`)
- **Primary Family**: `Cairo` (`AppTypography.fontPrimary`, weights `400–800`) with `Poppins` fallback.
- Letter-spacing is kept at `0` on primary body/heading styles so Arabic script connects cleanly without glyph breaks.
- Core styles: `balanceHero` (`34`), `totalHero` (`26`), `pageTitle` (`22`), `sectionTitle` (`19`), `appBarTitle` (`17`), `cardTitle` (`16`), `bodySemiBold` / `bodyMedium` (`14`), `bodyCompact` (`13`), `caption` (`12`), `micro` (`11`), `overline` (`10`).

## Spacing, Radius & Shadows
- **Spacing (`AppSpacing`)**: `xxs` (`4`), `xs` (`6`), `sm` (`8`), `md` (`12`), `lg` (`16`), `xl` (`20`), `xxl` (`24`), `navBarClearanceLg` (bottom padding clearing the floating glassy nav bar).
- **Radii (`AppRadii`)**: `radiusSm`, `radiusMd`, `radiusLg`, `radiusXl`, `radiusPill`.
- **Shadows (`AppShadows` / `context.colors.*Shadow`)**: Theme-aware elevation shadows (`xsShadow`, `cardShadow`, `navShadow`).

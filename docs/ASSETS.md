# Assets Inventory — Remas Land

All fonts, vector icons, and optimized WebP raster images are bundled locally in `assets/` for fast offline-first rendering. All asset paths are centralized in [app_assets.dart](../lib/core/constants/app_assets.dart).

> **Optimization Summary**: Raster images were audited, deduplicated (195 unused/duplicate files removed), resized, and converted to **WebP**, reducing bundled image assets from **113.91 MB → 1.36 MB** and release ARM64 APK size from **138.6 MB → ~24.5 MB (−82.3%)**. Unused fonts (`PlusJakartaSans`, `PlayfairDisplay`, `LiberationMono`) and video assets were removed.

## 1. Bundled Fonts (`assets/fonts/` — 11 files)
- **Cairo** (`AppTypography.fontPrimary`, weights `400`, `500`, `600`, `700`, `800`) — primary bilingual Arabic & Latin UI font:
  - `Cairo-Regular.ttf` (`400`), `Cairo-Medium.ttf` (`500`), `Cairo-SemiBold.ttf` (`600`), `Cairo-Bold.ttf` (`700`), `Cairo-ExtraBold.ttf` (`800`)
- **Poppins** (fallback Latin font, weights `400`, `500`, `600`, `700`, `800`):
  - `Poppins-Regular.ttf` (`400`), `Poppins-Medium.ttf` (`500`), `Poppins-SemiBold.ttf` (`600`), `Poppins-Bold.ttf` (`700`), `Poppins-ExtraBold.ttf` (`800`)

## 2. Vector Icons & Illustrations (`assets/icons/` — 18 files)
Rendered via `flutter_svg` with zero runtime network dependencies:
- Bottom navigation icons, empty-cart illustration, privilege card graphic, contactless NFC icon, explore grid dots, and UI action icons.

## 3. Raster Images (`assets/images/`)
- **`assets/images/` (42 files)**: Brand logos, cover carousel backgrounds & hero products, offer cards (`healthawiya`, `garas_elfosha`), empty-state illustrations (search, notifications, cart), Cairo map preview, user avatars, and localized category calligraphy labels (`cat_ar_1..7`, `cat_en_1..7`).
- **`assets/images/categories/` (8 files)**: Category photography tiles used in the 3-column Home category grid (`HomeCategoryIndex` / `CategoryHoverTileWidget`), which crossfade to localized calligraphy labels on hover/press.
- **`assets/images/products/` (72 WebP files, 1.63 MB — converted from 30.54 MB PNG/JPEG, −94.7%)**: Full product catalog organized into 8 category folders matching the 8 app categories:
  - `cheese/` (8), `desserts/` (14), `fresh natural/` (6), `milk/` (14), `packaged natural/` (8), `packaged vegan/` (7), `salad/` (9), `yogurt/` (6).
- **`assets/images/Photos/` (9 files)**: Legacy promotional banner photography.

## 4. App Launcher Icon (`assets/launcher/` — 1 file)
- `assets/launcher/icons.png` — configured via `flutter_launcher_icons` in `pubspec.yaml` for both Android and iOS (`remove_alpha_ios: true`).

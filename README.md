<div align="center">

# Birimm

**Calculator-first multi-currency app for Web, Windows, and Android.**

[English](README.md) · [Türkçe](README.tr.md)

[![Live Web](https://img.shields.io/badge/Web-birimm.nicat.dev-6D28D9?style=for-the-badge)](https://birimm.nicat.dev)
[![Release](https://img.shields.io/badge/Release-v2.0.0-111111?style=for-the-badge)](https://github.com/nikowtc/birimm/releases/latest)
[![Platform](https://img.shields.io/badge/Platforms-Web%20%7C%20Windows%20%7C%20Android-222222?style=for-the-badge)](https://github.com/nikowtc/birimm/releases/latest)

</div>

---

Birimm converts every amount through a single **USD reference** and totals the result in an independently selected output currency. Built with **Flutter**, it uses a quiet charcoal-and-cream interface (with an optional light theme), local-only persistence, and transparent live/cached rate status — it never invents placeholder prices.

## Download & Live App

| Platform | Download / Access | Notes |
| --- | --- | --- |
| **Web** | [birimm.nicat.dev](https://birimm.nicat.dev) | Runs directly in the browser |
| **Android** | [Birimm-v2.0.0.apk](https://github.com/nikowtc/birimm/releases/latest) | Release-signed APK (`dev.nicat.birimm`) |
| **Windows** | [Birimm-Windows.zip](https://github.com/nikowtc/birimm/releases/latest) | Extract the full folder and run `birimm.exe` |

## Highlights

- **Multi-row USD-referenced calculator** — Add unlimited fiat and crypto rows, support `.` / `,` decimals and signed values, skip empty rows, and withhold totals whenever a rate is missing instead of guessing.
- **Markets & real charts** — Browse CoinGecko assets (100 per page, up to 500), search/filter/sort, view **24h / 7d / 30d** price charts, and check dedicated **Fiat** and **Metals** tabs.
- **Favorites & History** — Save real fiat/crypto assets to Favorites and keep up to 100 calculation snapshots in History, comparing each **stored result** against a **current-rate recalculation**.
- **8 Interface Languages** — English, Turkish, Russian, Spanish, French, Simplified Chinese, Japanese, and Brazilian Portuguese.
- **Dark, Light & System themes** — Charcoal/cream dark mode by default with desktop navigation rail and mobile bottom bar.
- **Local-only privacy** — All preferences, favorites, history, and caches stay on your device via `shared_preferences`. No accounts, no cloud sync.

## Data Sources

- **Fiat rates:** [ExchangeRate-API](https://www.exchangerate-api.com/) (`https://open.er-api.com/v6/latest/USD`) — refreshes on launch if stale and hourly while open.
- **Crypto rates & markets:** [CoinGecko](https://www.coingecko.com/) — optional Demo API key via `--dart-define=COINGECKO_API_KEY=your_demo_key` to avoid public IP rate limits.

When a provider cannot be reached, Birimm retains the last usable snapshot, labels it **Cached** with its timestamp, or explicitly shows **Unavailable**. Rates are indicative and not financial advice.

## Build from Source

```powershell
flutter pub get

# Run locally
flutter run -d windows

# Release builds
flutter build web --release
flutter build windows --release
flutter build apk --release
```

> Internal Dart package name remains `calc2` for compatibility; Android ID is `dev.nicat.birimm`, Windows builds `birimm.exe`, and all user-facing branding is **Birimm**.

## Known Limitations

- CoinGecko's keyless public API is IP rate-limited; use a Demo API key for heavy usage.
- Fiat rates update roughly once per day on the free tier.
- Calculator row entry includes 18 curated crypto assets; Markets pages up to 500.
- Uses `double` arithmetic with display rounding — designed as an everyday calculator, not a settlement ledger.

## Developer

Built by **nikowtc** · [nicat.dev](https://nicat.dev)

Third-party packages and data providers are governed by their own licenses and terms. All rights reserved — no license is granted for unauthorized copying, redistribution, or commercial use of this repository's source code.


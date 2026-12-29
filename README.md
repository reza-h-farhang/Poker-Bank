# Poker Bank

Local-first poker session and bank management for a banker using one device. The app works offline, stores data in SQLite, and does not use accounts or a backend.

## Requirements

- Flutter 3.50+ / Dart 3.14+
- Windows for current development
- Visual Studio Build Tools with the Windows desktop workload
- Windows Developer Mode must be enabled so Flutter can create plugin symlinks. Open it with `start ms-settings:developers`.

macOS is required for a signed iOS build. It is not required to run or test the app on Windows.

## Setup

```powershell
flutter pub get
flutter analyze
flutter test
```

## Run on Windows

```powershell
flutter run -d windows
```

## Features

- Session setup, buy-in, top-up, cash-out, expenses, allocation, and settlement
- Append-only ledger and audit history
- Persian/English localization with RTL/LTR
- System, Light, and Dark themes
- `.pbank` backup/restore plus JSON, CSV, and PDF export

Amounts are integer toman. Poker hands are not tracked.

## Documentation

- [Product specification](PokerBank_Product_and_Technical_Spec.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Data model](docs/DATA_MODEL.md)
- [Accounting rules](docs/ACCOUNTING_RULES.md)
- [Agent working agreement](AGENTS.md)

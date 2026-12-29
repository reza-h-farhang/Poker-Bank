# AGENTS.md — Poker Bank

## Source of truth

1. `PokerBank_Product_and_Technical_Spec.md`
2. `docs/ACCOUNTING_RULES.md` for the implemented cash-flow assumptions

Do not invent extra business rules. Do not track poker hands. Do not add a backend.

## Constraints

- Local-first and offline
- Integer toman only
- Append-only financial history
- Structured forms for every edit
- Schema changes through migrations only

## Commands

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d windows
```

# Poker Bank --- Product & Technical Specification

**Document version:** 1.0\
**Status:** Agreed scope for initial implementation\
**Product type:** Personal, offline-first poker session and bank
management app\
**Primary target:** iOS (developed on Windows; iOS build/signing
performed on macOS cloud or another Mac environment)

------------------------------------------------------------------------

## 1. Product vision

Poker Bank is a lightweight personal application for a person acting as
the banker during poker sessions. It manages sessions, players, buy-ins,
top-ups, cash-outs, expense collection, final expense allocation,
settlement, and a complete auditable history.

The app is **not** intended to track poker hands, determine winners,
calculate split pots, or model poker rules. The banker must not be
required to record every hand. Real-world expense collection is entered
manually as it happens.

The most important product qualities are:

1.  Financial calculations must be correct and reconcilable.
2.  Every meaningful operation must be recorded in a permanent audit
    history.
3.  The app must remain useful without internet access or a backend.
4.  Data must survive app upgrades and be exportable/importable in full.
5.  The UI must be quick and practical for a banker using a phone during
    a game.
6.  All editable information must be changed through normal forms and
    controls, not by editing raw text or JSON.

## 2. Confirmed product decisions

The following decisions have been agreed:

-   The app supports both **Texas Hold'em** and **Omaha** session
    stages.
-   A session can contain multiple sequential stages, for example:
    -   Texas Hold'em for 40 minutes
    -   Omaha for 20 hands
    -   Texas Hold'em for 60 minutes
    -   Omaha for 40 hands
-   A stage can be defined by duration, number of hands, or (if
    supported in the UI) no limit. Stages are
    informational/session-management features; the app does not need to
    detect stage completion automatically.
-   Each session has a configurable buy-in unit, for example 500,000
    toman.
-   A player's initial buy-in and every top-up must be a positive
    multiple of the session buy-in unit. Example: with a 500,000 buy-in
    unit, 500,000 / 1,000,000 / 1,500,000 / 3,000,000 are valid.
-   Players may top up multiple times.
-   The banker manually records each player's cash-out amount at the end
    (or whenever they cash out).
-   The banker does **not** record individual poker hands, winners,
    losers, chops, split pots, or partial pot distributions.
-   Expense boxes are created before the game. Each box has a name and a
    target amount.
-   Example expense boxes:
    -   Venue rental: 1,000,000 toman
    -   Chip rental: 500,000 toman
    -   Banker fee: 500,000 toman
    -   Total target expenses: 2,000,000 toman
-   During the game, the banker manually enters the actual amount
    collected for expenses. Collection can be recorded in one or
    multiple entries. The app must not require a hand result or winner
    to record it.
-   Expense collection rules are configurable per session:
    -   percentage of a win (reference/rule only; not automatically
        enforceable because individual hands are not recorded)
    -   minimum fee
    -   maximum fee
    -   stop collecting when the target is fully funded
-   The percentage/minimum/maximum settings are retained as the agreed
    collection policy and can be displayed as a reminder/calculator. The
    app must not claim to automatically calculate the correct fee per
    hand without hand-level data.
-   The full configured expense target must be settled. The session must
    not silently close as fully settled if only part of the target has
    been collected. If the collected amount is short, the app must show
    the exact shortfall and require an explicit resolution (for example,
    record the missing amount as collected/covered, change the target
    with an audited edit, or leave the session unsettled). Never invent
    money or silently mark a shortfall as paid.
-   At the end of the game, the banker assigns each expense box to one
    or more players. A box can belong to one person or be shared among
    multiple people.
-   The allocation for a shared box must be explicit and sum exactly to
    100% (or exactly to the box amount using integer toman shares). Do
    not assume equal split unless the banker chooses it.
-   Expense allocations are added to the relevant player's final result
    as positive adjustments (they reduce that player's loss or increase
    their net result).
-   All session configuration and records can be edited through
    structured forms. Edits to financial or historical data must create
    audit entries; do not overwrite history without trace.
-   The app supports Persian and English, including RTL/LTR layout, and
    both Light and Dark themes.
-   The app is designed to work locally on one iPhone, with no account,
    server, or internet requirement.
-   A complete export/import facility is required so the user can retain
    history, move it, restore it, and preserve it across bug fixes and
    app upgrades.
-   The project is developed on Windows using Flutter. A final iOS
    build/signing step requires macOS; a cloud Mac or other Mac
    environment can be used. Windows alone cannot produce a signed iOS
    app.

## 3. Scope and non-goals

### In scope

-   Session creation, editing, starting, pausing/finishing, and closing.
-   Player management within a session.
-   Buy-in, top-up, cash-out and correction/reversal workflows.
-   Texas/Omaha stage schedule.
-   Expense box setup and tracking.
-   Manual expense collection.
-   Final box ownership/allocation.
-   Final player results and settlement report.
-   Full audit log and transaction history.
-   Local database, schema migrations, backup, restore, JSON/CSV/PDF
    exports.
-   Persian/English localization and Light/Dark themes.

### Explicitly out of scope for the initial version

-   Recording poker hands or card data.
-   Calculating winners, chops, side pots, split pots, or per-hand fees
    automatically.
-   Online multiplayer or syncing between multiple phones.
-   User accounts, cloud backend, remote database, or mandatory
    internet.
-   Poker game engine, blinds management, tournament clock, or chip
    inventory tracking (unless added later as a separate feature).
-   Automatic bank transfers or payment gateway integration.

## 4. Core terminology

-   **Session:** One complete poker gathering/game.
-   **Player:** A participant in a session.
-   **Buy-in unit:** The configured base amount used to validate initial
    buy-ins and top-ups.
-   **Initial buy-in:** The player's first contribution to enter the
    session.
-   **Top-up:** Additional money added by a player after joining.
-   **Cash-out:** Money the player takes away from the table / final
    amount recorded for the session.
-   **Stage:** A scheduled segment of the session, using Texas Hold'em
    or Omaha.
-   **Expense box:** A named expense category with a target amount
    (e.g. venue, chips, banker).
-   **Collection:** Actual money received into an expense box/fund
    during the game.
-   **Allocation:** The assignment of an expense box's settled amount to
    one or more players at the end.
-   **Adjustment:** An audited financial correction or an explicit
    non-game adjustment.
-   **Ledger:** Append-only record of financial transactions.
-   **Audit event:** A record of who performed an action, when, what
    changed, and why.

All monetary amounts must use integer values in the smallest supported
currency unit. Do not use floating-point numbers for money.

## 5. Financial rules and calculations

### 5.1 Buy-in and top-up validation

Let `buyInUnit` be the session buy-in amount.

For every initial buy-in and top-up:

-   amount must be greater than zero;
-   amount must be divisible by `buyInUnit`;
-   `amount % buyInUnit == 0`.

Example: `buyInUnit = 500_000`; valid values include 500,000, 1,000,000,
1,500,000 and 3,000,000. Invalid values include 600,000 and 1,250,000.

The app should allow a session setting to decide whether cash-outs can
be partial during the game. The initial implementation may support
partial cash-out records, while final cash-out is the sum of all
cash-out transactions for that player.

### 5.2 Player totals

For each player:

`TotalInvested = sum(InitialBuyIn transactions) + sum(TopUp transactions)`

`TotalCashOut = sum(all CashOut transactions)`

`ExpenseAdjustment = sum(final allocations assigned to the player)`

`PlayerNet = TotalCashOut - TotalInvested + ExpenseAdjustment`

Interpretation:

-   `PlayerNet > 0`: player is net winner.
-   `PlayerNet < 0`: player is net loser.
-   `PlayerNet == 0`: player is even / "kیت" (break-even), subject to
    the app's display terminology.

The app should display both the numeric result and a status label:
Winner, Loser, or Even/Kيت.

### 5.3 Expense boxes

Each expense box has at least:

-   stable ID;
-   name;
-   target amount;
-   currency;
-   sort order;
-   active/archived status;
-   created/updated timestamps;
-   audit history.

Example: - Venue: 1,000,000 - Chips: 500,000 - Banker: 500,000 - Total
target: 2,000,000

A box target can be edited using a form. A change after collection has
begun must be audited and must trigger recalculation/validation. Do not
discard existing collections.

### 5.4 Fee collection policy

Per session, allow configuration of:

-   percentage (example: 10%);
-   minimum per-hand reference amount (example: 10,000);
-   maximum per-hand reference amount (example: 150,000);
-   stop collection when the target is fully funded (enabled by
    default).

The reference formula is:

`ReferenceFee = min(MaxFee, max(MinFee, WinAmount * Percentage))`

However, because the app does not capture hand winners or win amounts,
it cannot calculate this fee automatically. It may provide a manual
calculator if the banker voluntarily enters a reference win amount, but
that calculation must not create a hand record or imply that the app
knows the actual pot distribution.

The actual collection operation is manual:

-   banker selects the expense box (or a general expense collection pool
    if the product model uses a pool);
-   banker enters the amount actually received;
-   app validates that it does not exceed the remaining target unless an
    explicit override is confirmed and audited;
-   app records a collection transaction with timestamp, amount,
    selected box, and optional note.

Prefer allocating collections directly to specific boxes so each box's
funding status is clear. If a single collection is intended to fund
multiple boxes, provide a structured allocation form whose allocations
sum exactly to the collection amount. Do not silently distribute money
across boxes.

### 5.5 Full expense settlement requirement

The configured expense target is expected to be fully settled. For
example, if total boxes equal 2,000,000, the final settlement must
account for the full 2,000,000.

Let:

`BoxCollected = sum(collections assigned to the box)`

`BoxRemaining = BoxTarget - BoxCollected`

A box is funded only when `BoxRemaining == 0`.

The session cannot be marked fully settled while any box has a positive
remaining amount. The UI must show the shortfall clearly and offer
explicit, audited resolution actions. Possible actions: 1. Record a real
additional collection. 2. Record an explicit sponsor/owner coverage or
other adjustment, clearly distinguished from money collected from
players. 3. Edit the box target with a reason, subject to audit. 4.
Leave the session in a pending/unsettled state.

Do not fabricate a collection or silently waive a target.

### 5.6 Expense allocation to players

At final settlement, assign each box to one or more players.

For each box: - allocations must reference existing session players; -
allocation amounts must be positive or zero as appropriate; - sum of
allocation amounts must equal the amount being allocated; - for a fully
funded box, the allocation total must equal the full box target; - if
multiple players share the box, the banker enters exact amounts or
percentages; - percentage allocations must be converted to integer
currency units using a deterministic rounding rule, and any remainder
must be explicitly assigned.

The expense allocation is a positive player adjustment:

`PlayerNet = TotalCashOut - TotalInvested + ExpenseAdjustment`

Important accounting distinction: - Expense collection is money removed
from player/table winnings and held in the expense fund. - Expense
allocation assigns the expense fund's value/benefit to responsible
players in the final player result. - Do not deduct the same expense
twice. - Keep collections and allocations as distinct ledger categories
and show both in reports.

### 5.7 Reconciliation

The app must calculate a reconciliation report before closing a session.

At minimum show: - total player buy-ins/top-ups; - total player
cash-outs; - total expense collections; - total expense allocations; -
total player net results; - unexplained difference; - unfunded expense
amount; - any unallocated expense amount; - any cash-out or transaction
validation warnings.

Because collected fees are taken from the game and later credited to the
people responsible for expenses, the accounting equation must be
explicitly defined and tested. Do not blindly assert
`sum(PlayerNet) == 0` without including the expense fund and the exact
cash-flow model.

For the common model where expense collection is deducted from the poker
winnings and the expense fund is then assigned to players as an
adjustment, the expected reconciliation is:

`sum(PlayerNet) + ExpenseFundRetainedByNonPlayers - OtherExternalAdjustments == 0`

The precise reconciliation equation must be derived from the chosen
transaction semantics and documented in code. If all expense allocations
are assigned to session players, the app must ensure the player-level
results and expense fund are not counted twice. Display any residual
difference as a blocking warning, not as a silently accepted result.

## 6. Session lifecycle

Suggested states:

1.  **Draft** --- session is being configured; players, stages, buy-in
    unit and expense boxes can be edited.
2.  **Running** --- session has started; operational transactions can be
    entered.
3.  **Review** --- game activity has ended; cash-outs, box allocations
    and reconciliation are being completed.
4.  **Settled** --- all required settlement conditions are satisfied and
    the result is locked as a settlement version.
5.  **Archived** --- historical session; read-only by default.

Rules: - State transitions must be explicit and audited. - A settled
session should not be silently edited. - To correct a settled session,
create a new settlement revision or reopen through an explicit, audited
action. - Recalculating settlement must create a new version and
preserve the previous version and its report. - The user must be able to
view prior settlement versions.

## 7. Main user flows

### 7.1 Create a session

1.  Tap New Session.
2.  Enter session title/name (optional).
3.  Select currency/display unit (default toman; be explicit whether
    stored amount is toman or rial).
4.  Set buy-in unit.
5.  Add players.
6.  Add stage schedule:
    -   game type: Texas Hold'em or Omaha;
    -   limit type: duration or hand count;
    -   numeric value and unit;
    -   order.
7.  Add expense boxes and target amounts.
8.  Configure fee policy: percentage, minimum, maximum, stop-at-target.
9.  Review summary and create session.

### 7.2 During a session

Quick actions should be prominent: - Add player (if allowed after
start). - Register buy-in/top-up. - Register cash-out. - Collect
expense. - View players and each player's current totals. - View expense
box funding progress. - View session timeline/audit history. - Change
current stage / mark stage complete.

All money-entry forms should: - use numeric keypad; - show currency
clearly; - validate positive amounts; - show confirmation for large or
unusual amounts; - require a note/reason for corrections and overrides.

### 7.3 End session and settlement

1.  Mark session as Review.
2.  Enter/finalize each player's cash-out amount (or ensure cash-out
    transactions sum to final output).
3.  Review expense boxes and collected amounts.
4.  Resolve any shortfall so the full target is accounted for.
5.  Assign each expense box to one or more players.
6.  Enter exact split amounts or percentages.
7.  Run reconciliation.
8.  Show settlement preview.
9.  Confirm and lock a settlement version.
10. Export PDF/CSV/JSON/backup if desired.

### 7.4 History

A session detail screen should show: - overview and status; - stage
schedule; - players; - financial summary; - expense boxes; - collection
transactions; - allocations; - settlement result and versions; -
complete chronological activity timeline.

History filters: - by session; - by player; - by event type; - by
date/time; - by transaction category.

## 8. UI/UX and visual design

### 8.1 Design direction

Premium, minimal, functional mobile interface. The app should feel like
a compact private banking/ledger tool rather than a poker game or
casino.

Support both: - **Dark theme:** deep charcoal/navy surfaces, restrained
blue accent, high contrast. - **Light theme:** clean off-white/light
neutral surfaces, same blue accent, readable typography.

Do not overuse gradients, glows, casino imagery, chips, cards, or
decorative effects. Prioritize speed, clarity, and numeric readability.

### 8.2 Localization

-   Languages: Persian and English.
-   Persian uses full RTL layout, not merely right-aligned text.
-   English uses LTR.
-   Directionality must apply to navigation, forms, lists, icons where
    appropriate, and number/currency layouts.
-   Provide an in-app language selector.
-   Provide an in-app theme selector: System / Light / Dark.
-   Currency default: toman, with clear labels. Avoid ambiguous
    unlabeled numbers.
-   Use locale-aware number formatting and digit presentation. Make sure
    calculations and stored values are locale-independent.

### 8.3 Navigation proposal

Use a simple bottom navigation with approximately: 1. **Home** ---
active/recent session and quick overview. 2. **Sessions** --- current
and past sessions. 3. **Players** --- player list/history (if global
player profiles are included). 4. **Settings** --- language, theme,
backup/import/export, app information.

Inside a session, use clear tabs or segmented navigation: - Overview -
Players - Expenses - Stages - History

Keep the most frequent actions accessible with one or two taps.

### 8.4 Form-first editing

All edits must use normal structured UI: - text fields for
names/notes; - numeric fields for money; - select controls for game type
and player; - date/time pickers when needed; - checkboxes/toggles for
options; - explicit Save/Cancel actions; - confirmation dialogs for
destructive or high-impact actions.

Never require the user to edit raw JSON, database records, or command
text.

### 8.5 Important screens

1.  Onboarding / first launch (minimal; explain local-only storage and
    backup importance).
2.  Home dashboard.
3.  Session list.
4.  Create/edit session wizard.
5.  Session overview.
6.  Player list and player detail.
7.  Add buy-in/top-up form.
8.  Add cash-out form.
9.  Expense box list and edit form.
10. Manual expense collection form.
11. Expense allocation form.
12. Settlement preview and reconciliation.
13. Session history/audit timeline.
14. Backup/export center.
15. Import/restore flow.
16. Settings (language, theme, currency display, backup preferences).

## 9. Architecture

### 9.1 Technology

-   Flutter (Dart).
-   Local SQLite database.
-   Riverpod for state management (or another clearly justified
    lightweight state solution).
-   Repository pattern for data access.
-   Feature-first modular structure.
-   Domain/accounting layer independent from Flutter widgets.
-   No backend or network dependency for core operation.
-   Cloud Mac build service may be used for iOS build/signing; Windows
    alone cannot create a signed iOS build.

Use maintained packages and pin compatible versions. Do not add packages
without a clear need.

### 9.2 Suggested project structure

``` text
poker_bank/
├── AGENTS.md
├── README.md
├── pubspec.yaml
├── analysis_options.yaml
├── assets/
│   ├── fonts/
│   ├── icons/
│   └── images/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── poker_bank_app.dart
│   │   ├── router.dart
│   │   └── bootstrap.dart
│   ├── core/
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── migrations/
│   │   │   └── seed/
│   │   ├── errors/
│   │   ├── localization/
│   │   ├── money/
│   │   ├── theme/
│   │   ├── backup/
│   │   ├── audit/
│   │   └── utils/
│   ├── features/
│   │   ├── dashboard/
│   │   ├── sessions/
│   │   ├── players/
│   │   ├── stages/
│   │   ├── transactions/
│   │   ├── expenses/
│   │   ├── settlement/
│   │   ├── history/
│   │   └── settings/
│   └── shared/
│       ├── widgets/
│       └── models/
├── test/
│   ├── unit/
│   │   ├── accounting/
│   │   ├── settlement/
│   │   └── validation/
│   ├── integration/
│   └── fixtures/
└── docs/
    ├── PRODUCT_SPEC.md
    ├── ACCOUNTING_RULES.md
    ├── DATA_MODEL.md
    └── BACKUP_FORMAT.md
```

### 9.3 Domain modules

-   Session management
-   Player management
-   Stage schedule
-   Financial ledger
-   Expense boxes and collection
-   Expense allocation
-   Settlement/reconciliation
-   Audit history
-   Backup/restore
-   Localization/theme

The accounting domain must not import Flutter UI classes.

## 10. Data model proposal

Use stable UUIDs for entities and integer minor currency units for
money. Decide and document whether the canonical stored unit is toman or
rial; recommended initial product unit is integer toman, because that is
the user's normal entry unit. Never mix toman and rial implicitly.

Core tables/entities:

-   `sessions`
-   `players`
-   `session_players`
-   `stages`
-   `expense_boxes`
-   `ledger_transactions`
-   `expense_collections`
-   `expense_allocations`
-   `audit_events`
-   `settlements`
-   `settlement_lines`
-   `app_settings`
-   `schema_metadata`

All records should include creation timestamps; mutable records should
also include updated timestamps and version/revision data where
appropriate.

### 10.1 Ledger transaction categories

At minimum: - initial_buy_in - top_up - cash_out - expense_collection -
expense_coverage (only if explicitly used to resolve shortfall) -
correction/reversal - manual_adjustment

Use append-only transaction semantics: - Never hard-delete financial
transactions. - Corrections are represented by reversal/compensating
entries and a replacement transaction. - Require a reason for reversals
and adjustments. - Link reversal entries to the original transaction. -
Make write operations atomic in SQLite transactions. - Use idempotency
keys or unique operation IDs to prevent accidental duplicate
submissions.

### 10.2 Audit events

Every important operation must generate an audit event containing: -
unique ID; - session ID where relevant; - event type; - timestamp; -
actor label (initially local user/banker; no account system required); -
entity type and ID; - before/after snapshot or structured changed
fields; - reason/note for sensitive edits; - related transaction ID
where relevant.

Audit log is append-only. A financial correction must leave both the
original and correction visible.

## 11. Backup, import, and export

Backup is a first-class feature, not an afterthought.

### 11.1 Full backup

Use a versioned `.pbank` archive (ZIP container) containing, at minimum:

``` text
backup.pbank
├── manifest.json
├── database.sqlite
├── audit-log.json
├── metadata.json
└── checksum.sha256
```

The exact layout may be refined during implementation, but it must be
versioned and documented.

Manifest should include: - backup format version; - app version; -
database schema version; - export timestamp; - currency/storage-unit
metadata; - checksum/hash metadata.

The database and audit history must be included. If audit history is
already stored in SQLite, exporting it separately is optional, but the
archive must remain self-validating.

### 11.2 Import/restore safety

-   Validate file extension and archive structure.
-   Validate manifest and checksum before modifying live data.
-   Reject corrupt, unsupported, or incomplete backups with a clear
    error.
-   Create an automatic pre-restore backup before replacing data.
-   Restore atomically: stage the new database, validate it, then
    replace the live database.
-   Never partially import into the live database.
-   Never silently merge two full backups.
-   Provide a clear confirmation that restore replaces current local
    data.
-   Preserve the original backup file.
-   Support database schema migrations after restore.
-   Keep old migration paths tested.
-   Consider a "dry run / inspect backup" screen showing sessions and
    export date before restore.

### 11.3 Other exports

-   JSON: portable structured export of sessions and records.
-   CSV: players, transactions, expense collections, allocations,
    settlement lines.
-   PDF: readable session report and settlement statement.
-   CSV/JSON exports must include stable IDs and timestamps so data can
    be reconciled externally.

### 11.4 Upgrade guarantees

App upgrades must not reset or recreate the database. Use explicit
SQLite schema migrations. Before risky migrations, create an automatic
local backup. If migration fails, retain/restore the prior database and
report the error.

## 12. Security and privacy

-   Local-first; no user account.
-   No analytics or telemetry by default.
-   No network calls required for core features.
-   Store database in the app's private application support/documents
    area, not a public shared folder.
-   Optional app lock with device authentication/Face ID where
    supported.
-   Encrypt exported backups with a user-supplied password if a
    reliable, maintained implementation is available. Do not invent
    custom cryptography.
-   Do not claim the SQLite database itself is encrypted unless database
    encryption is actually implemented.
-   Clearly warn that uninstalling the app may remove its local
    database; users should export backups regularly.

## 13. Testing requirements

The accounting engine must be test-first and deterministic.

Required unit tests include:

### Buy-in/top-up

-   valid multiples accepted;
-   non-multiples rejected;
-   zero/negative values rejected;
-   multiple top-ups sum correctly.

### Player net

-   positive result;
-   negative result;
-   exactly zero (Even/Kيت);
-   expense adjustment reduces loss/increases net.

### Expense collection

-   collection against one box;
-   multiple collections;
-   exact target completion;
-   partial funding and shortfall;
-   attempt to exceed target;
-   explicit override and audit;
-   collection assigned to multiple boxes with exact allocation.

### Expense allocation

-   one owner;
-   multiple owners;
-   exact amount splits;
-   percentage split rounding;
-   remainder handling;
-   allocation cannot exceed or fall short of funded amount at
    settlement.

### Ledger and audit

-   every financial operation creates a ledger entry and audit event;
-   reversal does not delete original;
-   duplicate submission is rejected;
-   atomic failure leaves no partial writes.

### Settlement and reconciliation

-   player totals correct;
-   expense allocations included exactly once;
-   expense collections not double-counted;
-   full target requirement enforced;
-   unresolved differences block settlement;
-   settlement revision preserves prior version.

### Backup and migration

-   full export/import round trip;
-   checksum mismatch rejected;
-   corrupt archive rejected;
-   unsupported format rejected;
-   restore failure leaves existing database untouched;
-   migration preserves all historical records;
-   backup from older supported schema can be restored and migrated.

Use property-based or randomized tests for accounting invariants where
practical. Add sample end-to-end fixtures.

## 14. Development phases

### Phase 1 --- Foundation (start here)

1.  Verify Flutter and Dart installation.
2.  Create Flutter project.
3.  Add linting and formatting.
4.  Set up localization (Persian/English) and theme (System/Light/Dark).
5.  Set up SQLite and schema versioning.
6.  Create core money type/formatting and validation.
7.  Create domain/repository boundaries.
8.  Add initial tests and CI-friendly commands.
9.  Add project documentation and `AGENTS.md`.

**Do not build the full UI yet.**

### Phase 2 --- Accounting core

Implement session, player, ledger, buy-in, top-up, cash-out, expense
box, collection, allocation, settlement and reconciliation domain logic
with tests.

### Phase 3 --- Backup and history

Implement append-only audit, correction workflows, `.pbank`
export/import, JSON/CSV export, migrations and restore tests.

### Phase 4 --- Functional UI

Implement session setup, in-game quick actions, expense tracking,
settlement and history screens.

### Phase 5 --- Polish and iOS delivery

Accessibility, localization QA, RTL QA, theme QA, performance, device
testing, backup/restore UX, cloud Mac iOS build and private
installation.

------------------------------------------------------------------------

# 15. Important unresolved accounting questions

Do not guess these silently. The agent should document assumptions and
keep the accounting engine configurable where possible.

1.  **Currency unit:** The user says toman. Confirm that all amounts are
    entered and stored as integer toman (not rial).
2.  **How is the expense collection fund represented in the final table
    balance?** Fees are manually collected from the game/winners, but
    the app does not know which player paid them. The app must model the
    total collection as an expense fund, not attribute it to a
    particular player unless the banker enters that attribution.
3.  **What does "full 2,000,000 settlement" mean when actual collections
    are below target?** The agreed rule is that the full target must be
    settled. The app must require explicit coverage/adjustment or a
    target edit; it cannot invent collection.
4.  **Expense allocation:** Confirm whether the amount assigned to
    owners is always the full box target, even if a box was funded
    through an explicit non-player coverage.
5.  **Cash-out semantics:** Confirm whether players can cash out
    partially during a session and return later, and whether the final
    cash-out is the sum of all cash-out transactions.
6.  **Player net and table balance:** The app must show a reconciliation
    formula derived from the exact cash-flow model. Do not use a
    simplistic zero-sum assertion if expense money is held outside
    player cash-outs.

These questions should be raised before implementing settlement logic.
Other Phase 1 foundation work can proceed.

------------------------------------------------------------------------

# 16. Definition of done for the first implementation milestone

Phase 1 is complete when:

-   Flutter project runs on Windows.
-   `flutter analyze` passes.
-   Unit tests pass.
-   Persian and English localization switches correctly.
-   RTL/LTR direction switches correctly.
-   System/Light/Dark theme works.
-   SQLite opens and stores a sample session locally.
-   Database schema version is recorded.
-   A migration test proves a prior schema can be upgraded without
    losing sample data.
-   Repository contains `AGENTS.md`, `README.md`, and the core
    documentation.
-   No backend, account, or network dependency has been introduced.

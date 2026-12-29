import '../../../core/errors/domain_exception.dart';
import '../../../core/money/money.dart';
import '../../expenses/domain/expense_allocation.dart';
import '../../expenses/domain/expense_box.dart';
import '../../players/domain/player.dart';
import '../../transactions/domain/ledger_entry.dart';
import 'settlement.dart';

/// Pure accounting rules. No Flutter or SQLite imports.
///
/// Cash-flow model:
/// - Buy-in and top-up put money on the table.
/// - Cash-out returns money to a player.
/// - Expense collection removes money from the table into the expense fund.
///   The payer is unknown unless the banker records it; collections are not
///   attributed to a player.
/// - Coverage adds value to the expense fund from outside the table.
/// - Allocation credits the full box target to session players and is not a
///   second cash movement.
///
/// Expected identity when every chip is cashed out and every box is funded:
/// `sum(PlayerNet) - Coverage == 0`
/// which is the spec equation with retained non-player fund = 0 and external
/// adjustments = coverage.
abstract final class Accounting {
  static List<LedgerEntry> effective(List<LedgerEntry> entries) {
    final reversed = {
      for (final entry in entries)
        if (entry.reversesId != null) entry.reversesId!,
    };
    return [
      for (final entry in entries)
        if (entry.category != LedgerCategory.reversal &&
            !reversed.contains(entry.id))
          entry,
    ];
  }

  static List<PlayerTotals> playerTotals({
    required List<SessionPlayer> players,
    required List<LedgerEntry> ledger,
    required List<ExpenseAllocation> allocations,
  }) {
    final live = effective(ledger);
    return [
      for (final player in players) _playerTotal(player, live, allocations),
    ];
  }

  static PlayerTotals _playerTotal(
    SessionPlayer player,
    List<LedgerEntry> live,
    List<ExpenseAllocation> allocations,
  ) {
    final invested = Money.sum([
      for (final entry in live)
        if (entry.playerId == player.playerId &&
            (entry.category == LedgerCategory.initialBuyIn ||
                entry.category == LedgerCategory.topUp))
          entry.amount,
    ]);
    final cashOut = Money.sum([
      for (final entry in live)
        if (entry.playerId == player.playerId &&
            entry.category == LedgerCategory.cashOut)
          entry.amount,
    ]);
    final adjustment = Money.sum([
      for (final allocation in allocations)
        if (allocation.playerId == player.playerId) allocation.amount,
    ]);
    return PlayerTotals(
      playerId: player.playerId,
      name: player.name,
      invested: invested,
      cashOut: cashOut,
      expenseAdjustment: adjustment,
      net: cashOut - invested + adjustment,
    );
  }

  static List<BoxFunding> boxFunding({
    required List<ExpenseBox> boxes,
    required List<LedgerEntry> ledger,
    required List<ExpenseAllocation> allocations,
  }) {
    final live = effective(ledger);
    return [
      for (final box in boxes)
        if (!box.archived)
          BoxFunding(
            boxId: box.id,
            name: box.name,
            target: box.target,
            collected: Money.sum([
              for (final entry in live)
                if (entry.boxId == box.id &&
                    entry.category == LedgerCategory.expenseCollection)
                  entry.amount,
            ]),
            covered: Money.sum([
              for (final entry in live)
                if (entry.boxId == box.id &&
                    entry.category == LedgerCategory.expenseCoverage)
                  entry.amount,
            ]),
            allocated: Money.sum([
              for (final allocation in allocations)
                if (allocation.boxId == box.id) allocation.amount,
            ]),
          ),
    ];
  }

  static ReconciliationReport reconcile({
    required List<SessionPlayer> players,
    required List<ExpenseBox> boxes,
    required List<LedgerEntry> ledger,
    required List<ExpenseAllocation> allocations,
  }) {
    final totals = playerTotals(
      players: players,
      ledger: ledger,
      allocations: allocations,
    );
    final funding = boxFunding(
      boxes: boxes,
      ledger: ledger,
      allocations: allocations,
    );
    final live = effective(ledger);
    final invested = Money.sum(totals.map((item) => item.invested));
    final cashOut = Money.sum(totals.map((item) => item.cashOut));
    final collections = Money.sum(funding.map((item) => item.collected));
    final coverage = Money.sum(funding.map((item) => item.covered));
    final allocated = Money.sum(funding.map((item) => item.allocated));
    final playerNet = Money.sum(totals.map((item) => item.net));
    final unfunded = Money.sum([
      for (final box in funding)
        if (box.remaining.isPositive) box.remaining,
    ]);
    final unallocated = Money.sum([
      for (final box in funding) box.target - box.allocated,
    ]);
    final missing = [
      for (final total in totals)
        if (total.invested.isPositive &&
            !live.any(
              (entry) =>
                  entry.playerId == total.playerId &&
                  entry.category == LedgerCategory.cashOut,
            ))
          total.playerId,
    ];
    return ReconciliationReport(
      totalInvested: invested,
      totalCashOut: cashOut,
      totalCollections: collections,
      totalCoverage: coverage,
      totalAllocations: allocated,
      totalPlayerNet: playerNet,
      unfundedAmount: unfunded,
      unallocatedAmount: unallocated,
      tableResidual: invested - cashOut - collections,
      unexplainedDifference: playerNet - coverage,
      playersMissingCashOut: missing,
    );
  }

  /// Reference fee calculator. Truncates toward zero. Does not create a hand.
  static int referenceFee({
    required int winAmount,
    required int percent,
    required int minFee,
    required int maxFee,
  }) {
    if (winAmount < 0 || percent < 0) {
      throw const ValidationException(
        DomainErrorCode.nonPositiveAmount,
        'Fee inputs must be zero or positive',
      );
    }
    var fee = (winAmount * percent) ~/ 100;
    if (fee < minFee) fee = minFee;
    if (maxFee > 0 && fee > maxFee) fee = maxFee;
    return fee;
  }

  /// Converts integer percents that sum to 100 into toman shares.
  /// Remainders use the largest-remainder method, ties broken by list order.
  static List<int> splitByPercent(int total, List<int> percents) {
    if (total < 0 || percents.isEmpty) {
      throw const ValidationException(
        DomainErrorCode.invalidSplit,
        'Split total and percents are invalid',
      );
    }
    final sum = percents.fold<int>(0, (a, b) => a + b);
    if (sum != 100 || percents.any((value) => value < 0)) {
      throw const ValidationException(
        DomainErrorCode.invalidSplit,
        'Percents must be non-negative and sum to 100',
      );
    }
    final shares = [for (final percent in percents) (total * percent) ~/ 100];
    var remainder = total - shares.fold<int>(0, (a, b) => a + b);
    final order = List<int>.generate(percents.length, (index) => index)
      ..sort((a, b) {
        final fracA = (total * percents[a]) % 100;
        final fracB = (total * percents[b]) % 100;
        final compared = fracB.compareTo(fracA);
        return compared != 0 ? compared : a.compareTo(b);
      });
    var cursor = 0;
    while (remainder > 0) {
      shares[order[cursor % order.length]] += 1;
      remainder -= 1;
      cursor += 1;
    }
    return shares;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:poker_bank/core/money/money.dart';
import 'package:poker_bank/features/expenses/domain/expense_allocation.dart';
import 'package:poker_bank/features/expenses/domain/expense_box.dart';
import 'package:poker_bank/features/players/domain/player.dart';
import 'package:poker_bank/features/settlement/domain/accounting.dart';
import 'package:poker_bank/features/settlement/domain/settlement.dart';
import 'package:poker_bank/features/transactions/domain/ledger_entry.dart';

void main() {
  final now = DateTime.utc(2026, 12, 29);
  const players = [
    SessionPlayer(sessionId: 's', playerId: 'a', name: 'Ali', sortOrder: 0),
    SessionPlayer(sessionId: 's', playerId: 'b', name: 'Sara', sortOrder: 1),
  ];
  final box = ExpenseBox(
    id: 'box',
    sessionId: 's',
    name: 'Venue',
    target: const Money(200000),
    sortOrder: 0,
    archived: false,
    createdAt: now,
    updatedAt: now,
  );

  LedgerEntry entry({
    required String id,
    required LedgerCategory category,
    required int amount,
    String? playerId,
    String? boxId,
    String? reversesId,
  }) {
    return LedgerEntry(
      id: id,
      sessionId: 's',
      category: category,
      amount: Money(amount),
      operationId: id,
      createdAt: now,
      playerId: playerId,
      boxId: boxId,
      reversesId: reversesId,
    );
  }

  test('player net includes cash-out, invested, and expense adjustment', () {
    final totals = Accounting.playerTotals(
      players: players,
      ledger: [
        entry(
          id: '1',
          category: LedgerCategory.initialBuyIn,
          amount: 500000,
          playerId: 'a',
        ),
        entry(
          id: '2',
          category: LedgerCategory.initialBuyIn,
          amount: 500000,
          playerId: 'b',
        ),
        entry(
          id: '3',
          category: LedgerCategory.topUp,
          amount: 500000,
          playerId: 'a',
        ),
        entry(
          id: '4',
          category: LedgerCategory.cashOut,
          amount: 1200000,
          playerId: 'a',
        ),
        entry(
          id: '5',
          category: LedgerCategory.cashOut,
          amount: 100000,
          playerId: 'b',
        ),
      ],
      allocations: [
        ExpenseAllocation(
          id: 'al',
          sessionId: 's',
          boxId: 'box',
          playerId: 'b',
          amount: const Money(200000),
          createdAt: now,
        ),
      ],
    );
    expect(totals[0].invested.amount, 1000000);
    expect(totals[0].net.amount, 200000);
    expect(totals[0].status, PlayerResultStatus.winner);
    expect(totals[1].net.amount, -200000);
    expect(totals[1].status, PlayerResultStatus.loser);
  });

  test('even result is detected at zero', () {
    final totals = Accounting.playerTotals(
      players: [players.first],
      ledger: [
        entry(
          id: '1',
          category: LedgerCategory.initialBuyIn,
          amount: 500000,
          playerId: 'a',
        ),
        entry(
          id: '2',
          category: LedgerCategory.cashOut,
          amount: 500000,
          playerId: 'a',
        ),
      ],
      allocations: const [],
    );
    expect(totals.single.status, PlayerResultStatus.even);
    expect(totals.single.tableStatus, PlayerResultStatus.even);
  });

  test('table status stays even when a box credit is added', () {
    final totals = Accounting.playerTotals(
      players: [players.first],
      ledger: [
        entry(
          id: '1',
          category: LedgerCategory.initialBuyIn,
          amount: 500000,
          playerId: 'a',
        ),
        entry(
          id: '2',
          category: LedgerCategory.cashOut,
          amount: 500000,
          playerId: 'a',
        ),
      ],
      allocations: [
        ExpenseAllocation(
          id: 'al',
          sessionId: 's',
          boxId: 'box',
          playerId: 'a',
          amount: const Money(200000),
          createdAt: now,
        ),
      ],
    );
    expect(totals.single.tableNet.amount, 0);
    expect(totals.single.tableStatus, PlayerResultStatus.even);
    expect(totals.single.net.amount, 200000);
  });

  test('reversed buy-in is excluded from totals', () {
    final totals = Accounting.playerTotals(
      players: [players.first],
      ledger: [
        entry(
          id: '1',
          category: LedgerCategory.initialBuyIn,
          amount: 500000,
          playerId: 'a',
        ),
        entry(
          id: '2',
          category: LedgerCategory.reversal,
          amount: 500000,
          playerId: 'a',
          reversesId: '1',
        ),
      ],
      allocations: const [],
    );
    expect(totals.single.invested.amount, 0);
  });

  test('reconciliation balances a fully collected and allocated session', () {
    final report = Accounting.reconcile(
      players: players,
      boxes: [box],
      ledger: [
        entry(
          id: '1',
          category: LedgerCategory.initialBuyIn,
          amount: 500000,
          playerId: 'a',
        ),
        entry(
          id: '2',
          category: LedgerCategory.initialBuyIn,
          amount: 500000,
          playerId: 'b',
        ),
        entry(
          id: '3',
          category: LedgerCategory.expenseCollection,
          amount: 200000,
          boxId: 'box',
        ),
        entry(
          id: '4',
          category: LedgerCategory.cashOut,
          amount: 500000,
          playerId: 'a',
        ),
        entry(
          id: '5',
          category: LedgerCategory.cashOut,
          amount: 300000,
          playerId: 'b',
        ),
      ],
      allocations: [
        ExpenseAllocation(
          id: 'al',
          sessionId: 's',
          boxId: 'box',
          playerId: 'b',
          amount: const Money(200000),
          createdAt: now,
        ),
      ],
    );
    expect(report.canSettle, isTrue);
    expect(report.unexplainedDifference.amount, 0);
    expect(report.tableResidual.amount, 0);
  });

  test('shortfall blocks settlement', () {
    final report = Accounting.reconcile(
      players: players,
      boxes: [box],
      ledger: [
        entry(
          id: '1',
          category: LedgerCategory.initialBuyIn,
          amount: 500000,
          playerId: 'a',
        ),
        entry(
          id: '2',
          category: LedgerCategory.cashOut,
          amount: 500000,
          playerId: 'a',
        ),
      ],
      allocations: const [],
    );
    expect(report.unfundedAmount.amount, 200000);
    expect(report.canSettle, isFalse);
  });

  test('percent split assigns remainder deterministically', () {
    expect(Accounting.splitByPercent(100, [33, 33, 34]), [33, 33, 34]);
    expect(Accounting.splitByPercent(1000, [50, 50]), [500, 500]);
    expect(
      Accounting.referenceFee(
        winAmount: 200000,
        percent: 10,
        minFee: 10000,
        maxFee: 15000,
      ),
      15000,
    );
  });
}

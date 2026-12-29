import '../../../core/audit/audit_event.dart';
import '../../expenses/domain/expense_allocation.dart';
import '../../expenses/domain/expense_box.dart';
import '../../players/domain/player.dart';
import '../../settlement/domain/settlement.dart';
import '../../stages/domain/stage.dart';
import '../../transactions/domain/ledger_entry.dart';
import 'poker_session.dart';

/// In-memory view of one session and its related records.
final class SessionSnapshot {
  const SessionSnapshot({
    required this.session,
    required this.players,
    required this.stages,
    required this.boxes,
    required this.ledger,
    required this.allocations,
    required this.audit,
    required this.settlements,
    required this.playerTotals,
    required this.boxFunding,
    required this.reconciliation,
  });

  final PokerSession session;
  final List<SessionPlayer> players;
  final List<Stage> stages;
  final List<ExpenseBox> boxes;
  final List<LedgerEntry> ledger;
  final List<ExpenseAllocation> allocations;
  final List<AuditEvent> audit;
  final List<SettlementRecord> settlements;
  final List<PlayerTotals> playerTotals;
  final List<BoxFunding> boxFunding;
  final ReconciliationReport reconciliation;
}

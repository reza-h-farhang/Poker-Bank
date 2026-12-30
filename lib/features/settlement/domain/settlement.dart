import '../../../core/money/money.dart';

enum PlayerResultStatus { winner, loser, even }

final class PlayerTotals {
  const PlayerTotals({
    required this.playerId,
    required this.name,
    required this.invested,
    required this.cashOut,
    required this.expenseAdjustment,
    required this.net,
  });

  final String playerId;
  final String name;
  final Money invested;
  final Money cashOut;
  final Money expenseAdjustment;
  final Money net;

  /// Settlement net, including expense-box credits.
  PlayerResultStatus get status => _statusFor(net);

  /// Table result from cash-out minus buy-ins, before box credits.
  Money get tableNet => cashOut - invested;

  PlayerResultStatus get tableStatus => _statusFor(tableNet);

  static PlayerResultStatus _statusFor(Money amount) {
    if (amount.isPositive) return PlayerResultStatus.winner;
    if (amount.isNegative) return PlayerResultStatus.loser;
    return PlayerResultStatus.even;
  }
}

final class BoxFunding {
  const BoxFunding({
    required this.boxId,
    required this.name,
    required this.target,
    required this.collected,
    required this.covered,
    required this.allocated,
  });

  final String boxId;
  final String name;
  final Money target;
  final Money collected;
  final Money covered;
  final Money allocated;

  Money get funded => collected + covered;
  Money get remaining => target - funded;
  bool get isFunded => remaining.isZero;
}

final class ReconciliationReport {
  const ReconciliationReport({
    required this.totalInvested,
    required this.totalCashOut,
    required this.totalCollections,
    required this.totalCoverage,
    required this.totalAllocations,
    required this.totalPlayerNet,
    required this.unfundedAmount,
    required this.unallocatedAmount,
    required this.tableResidual,
    required this.unexplainedDifference,
    required this.playersMissingCashOut,
  });

  final Money totalInvested;
  final Money totalCashOut;
  final Money totalCollections;
  final Money totalCoverage;
  final Money totalAllocations;
  final Money totalPlayerNet;
  final Money unfundedAmount;
  final Money unallocatedAmount;
  final Money tableResidual;
  final Money unexplainedDifference;
  final List<String> playersMissingCashOut;

  bool get canSettle =>
      unfundedAmount.isZero &&
      unallocatedAmount.isZero &&
      tableResidual.isZero &&
      unexplainedDifference.isZero &&
      playersMissingCashOut.isEmpty;
}

final class SettlementRecord {
  const SettlementRecord({
    required this.id,
    required this.sessionId,
    required this.version,
    required this.createdAt,
    required this.reportJson,
  });

  final String id;
  final String sessionId;
  final int version;
  final DateTime createdAt;
  final String reportJson;
}

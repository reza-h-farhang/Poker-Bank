import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:pdf/widgets.dart' as pw;

import '../../features/sessions/domain/session_snapshot.dart';

/// JSON, CSV, and PDF exports for one session snapshot.
final class ExportService {
  Future<File> writeJson(Directory directory, SessionSnapshot snapshot) {
    final payload = {
      'sessionId': snapshot.session.id,
      'title': snapshot.session.title,
      'status': snapshot.session.status.storageValue,
      'buyInUnit': snapshot.session.buyInUnit.amount,
      'currency': snapshot.session.currency.code,
      'players': [
        for (final total in snapshot.playerTotals)
          {
            'playerId': total.playerId,
            'name': total.name,
            'invested': total.invested.amount,
            'cashOut': total.cashOut.amount,
            'expenseAdjustment': total.expenseAdjustment.amount,
            'net': total.net.amount,
          },
      ],
      'ledger': [
        for (final entry in snapshot.ledger)
          {
            'id': entry.id,
            'category': entry.category.storageValue,
            'amount': entry.amount.amount,
            'playerId': entry.playerId,
            'boxId': entry.boxId,
            'createdAt': entry.createdAt.toUtc().toIso8601String(),
            'reversesId': entry.reversesId,
          },
      ],
    };
    return _write(
      directory,
      'session-${snapshot.session.id}.json',
      utf8.encode(const JsonEncoder.withIndent('  ').convert(payload)),
    );
  }

  Future<File> writeCsv(Directory directory, SessionSnapshot snapshot) {
    final buffer = StringBuffer(
      'playerId,name,invested,cashOut,expenseAdjustment,net\n',
    );
    for (final total in snapshot.playerTotals) {
      buffer.writeln(
        '${total.playerId},${_csv(total.name)},${total.invested.amount},'
        '${total.cashOut.amount},${total.expenseAdjustment.amount},${total.net.amount}',
      );
    }
    buffer.writeln();
    buffer.writeln('id,category,amount,playerId,boxId,createdAt');
    for (final entry in snapshot.ledger) {
      buffer.writeln(
        '${entry.id},${entry.category.storageValue},${entry.amount.amount},'
        '${entry.playerId ?? ''},${entry.boxId ?? ''},'
        '${entry.createdAt.toUtc().toIso8601String()}',
      );
    }
    return _write(
      directory,
      'session-${snapshot.session.id}.csv',
      utf8.encode(buffer.toString()),
    );
  }

  Future<File> writePdf(Directory directory, SessionSnapshot snapshot) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text('Poker Bank settlement'),
          pw.SizedBox(height: 8),
          pw.Text(snapshot.session.title ?? snapshot.session.id),
          pw.Text('Status: ${snapshot.session.status.storageValue}'),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: const ['Player', 'Invested', 'Cash-out', 'Expense', 'Net'],
            data: [
              for (final total in snapshot.playerTotals)
                [
                  total.name,
                  '${total.invested.amount}',
                  '${total.cashOut.amount}',
                  '${total.expenseAdjustment.amount}',
                  '${total.net.amount}',
                ],
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Unexplained difference: ${snapshot.reconciliation.unexplainedDifference.amount}',
          ),
        ],
      ),
    );
    return _write(
      directory,
      'session-${snapshot.session.id}.pdf',
      await doc.save(),
    );
  }

  Future<File> _write(Directory directory, String name, List<int> bytes) async {
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  String _csv(String value) => '"${value.replaceAll('"', '""')}"';
}

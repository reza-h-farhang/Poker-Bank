import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../database/schema.dart';
import '../errors/domain_exception.dart';

const int backupFormatVersion = 1;

/// Versioned `.pbank` archive: ZIP with manifest, database, metadata, checksum.
final class BackupService {
  BackupService({required this.databasePath, required this.schemaVersion});

  final String databasePath;
  final int schemaVersion;

  Future<File> exportTo(Directory directory) async {
    await Directory(directory.path).create(recursive: true);
    final dbBytes = await File(databasePath).readAsBytes();
    final checksum = sha256.convert(dbBytes).toString();
    final exportedAt = DateTime.now().toUtc().toIso8601String();
    final manifest = {
      'formatVersion': backupFormatVersion,
      'appVersion': '1.0.0',
      'schemaVersion': schemaVersion,
      'exportedAt': exportedAt,
      'currency': 'TOMAN',
      'checksum': checksum,
    };
    final metadata = {
      'exportedAt': exportedAt,
      'databaseFile': 'database.sqlite',
    };
    final archive = Archive()
      ..addFile(ArchiveFile.string('manifest.json', jsonEncode(manifest)))
      ..addFile(ArchiveFile.bytes('database.sqlite', dbBytes))
      ..addFile(ArchiveFile.string('metadata.json', jsonEncode(metadata)))
      ..addFile(ArchiveFile.string('checksum.sha256', checksum));
    final encoded = ZipEncoder().encode(archive);
    final file = File(
      p.join(
        directory.path,
        'poker-bank-${exportedAt.replaceAll(':', '')}.pbank',
      ),
    );
    await file.writeAsBytes(encoded, flush: true);
    return file;
  }

  Future<BackupInspection> inspect(File file) async {
    final decoded = await _decode(file);
    return BackupInspection(
      exportedAt: decoded.manifest['exportedAt']! as String,
      schemaVersion: decoded.manifest['schemaVersion']! as int,
      sessionHint: decoded.sessionCount,
    );
  }

  /// Replaces the live database after validation. Caller must close and reopen.
  Future<void> restore(File file, {required Directory backupDirectory}) async {
    final decoded = await _decode(file);
    final live = File(databasePath);
    if (await live.exists()) {
      await backupDirectory.create(recursive: true);
      final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
        ':',
        '',
      );
      await live.copy(p.join(backupDirectory.path, 'pre-restore-$stamp.db'));
    }
    final staging = File('$databasePath.restoring');
    await staging.writeAsBytes(decoded.databaseBytes, flush: true);
    if (await live.exists()) {
      await live.delete();
    }
    await staging.rename(databasePath);
  }

  Future<_DecodedBackup> _decode(File file) async {
    if (!file.path.toLowerCase().endsWith('.pbank')) {
      throw const ValidationException(
        DomainErrorCode.backupInvalid,
        'Backup must use the .pbank extension',
      );
    }
    late final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(await file.readAsBytes());
    } catch (_) {
      throw const ValidationException(
        DomainErrorCode.backupInvalid,
        'Backup archive is corrupt',
      );
    }
    ArchiveFile? find(String name) {
      for (final entry in archive.files) {
        if (entry.name == name) return entry;
      }
      return null;
    }

    final manifestFile = find('manifest.json');
    final databaseFile = find('database.sqlite');
    final checksumFile = find('checksum.sha256');
    if (manifestFile == null || databaseFile == null || checksumFile == null) {
      throw const ValidationException(
        DomainErrorCode.backupInvalid,
        'Backup is missing required files',
      );
    }
    final manifest =
        jsonDecode(utf8.decode(manifestFile.content)) as Map<String, Object?>;
    if (manifest['formatVersion'] != backupFormatVersion) {
      throw const ValidationException(
        DomainErrorCode.backupInvalid,
        'Unsupported backup format',
      );
    }
    final bytes = Uint8List.fromList(databaseFile.content);
    final checksum = sha256.convert(bytes).toString();
    final expected = utf8.decode(checksumFile.content).trim();
    if (checksum != expected || manifest['checksum'] != checksum) {
      throw const ValidationException(
        DomainErrorCode.backupInvalid,
        'Backup checksum mismatch',
      );
    }
    return _DecodedBackup(
      manifest: manifest,
      databaseBytes: bytes,
      sessionCount: 0,
    );
  }
}

final class BackupInspection {
  const BackupInspection({
    required this.exportedAt,
    required this.schemaVersion,
    required this.sessionHint,
  });

  final String exportedAt;
  final int schemaVersion;
  final int sessionHint;
}

final class _DecodedBackup {
  const _DecodedBackup({
    required this.manifest,
    required this.databaseBytes,
    required this.sessionCount,
  });

  final Map<String, Object?> manifest;
  final Uint8List databaseBytes;
  final int sessionCount;
}

int get expectedSchemaVersion => currentSchemaVersion;

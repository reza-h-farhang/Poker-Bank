import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Schedules a stage-end alarm that can sound while the device is locked.
///
/// Native iOS and Android handlers own the lock-screen notification. The Dart
/// timer covers in-app alerts and Windows while the process is alive.
final class StageAlarm {
  StageAlarm._();

  static final StageAlarm instance = StageAlarm._();

  static const _channel = MethodChannel('poker_bank/stage_alarm');
  final _timers = <String, Timer>{};
  void Function(String stageId)? onDue;

  Future<void> initialize() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('initialize');
    } on MissingPluginException {
      // Desktop tests and hosts without the native handler still use timers.
    } on PlatformException {
      // Permission prompts can fail without blocking session play.
    }
  }

  Future<void> schedule({
    required String stageId,
    required DateTime endsAtUtc,
    required String title,
    required String body,
  }) async {
    await cancel(stageId);
    final delay = endsAtUtc.difference(DateTime.now().toUtc());
    if (delay <= Duration.zero) {
      await showNow(stageId: stageId, title: title, body: body);
      onDue?.call(stageId);
      return;
    }
    _timers[stageId] = Timer(delay, () {
      onDue?.call(stageId);
      unawaited(showNow(stageId: stageId, title: title, body: body));
    });
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('schedule', {
        'id': stageId,
        'whenMillis': endsAtUtc.millisecondsSinceEpoch,
        'title': title,
        'body': body,
      });
    } on MissingPluginException {
      // Timer above still fires while the process is alive.
    }
  }

  Future<void> cancel(String stageId) async {
    _timers.remove(stageId)?.cancel();
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('cancel', {'id': stageId});
    } on MissingPluginException {
      // Ignore hosts without native alarms.
    }
  }

  Future<void> showNow({
    required String stageId,
    required String title,
    required String body,
  }) async {
    try {
      await SystemSound.play(SystemSoundType.alert);
      await HapticFeedback.heavyImpact();
    } catch (_) {}
    if (!kIsWeb && Platform.isWindows) {
      unawaited(_windowsToast(title, body));
    }
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('showNow', {
        'id': stageId,
        'title': title,
        'body': body,
      });
    } on MissingPluginException {
      // In-app sound already played.
    }
  }

  Future<void> _windowsToast(String title, String body) async {
    final safeTitle = title.replaceAll("'", "''");
    final safeBody = body.replaceAll("'", "''");
    final script =
        '''
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
\$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
\$xml.LoadXml('<toast><visual><binding template="ToastGeneric"><text>$safeTitle</text><text>$safeBody</text></binding></visual><audio src="ms-winsoundevent:Notification.Looping.Alarm"/></toast>')
\$toast = [Windows.UI.Notifications.ToastNotification]::new(\$xml)
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier('Poker Bank').Show(\$toast)
''';
    try {
      await Process.run('powershell', ['-NoProfile', '-Command', script]);
    } catch (_) {}
  }
}

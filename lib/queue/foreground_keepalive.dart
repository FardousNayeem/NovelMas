import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../core/log.dart';
import '../core/platform_caps.dart';
import 'download_manager.dart';

/// Keeps the Android process alive while a job is running.
///
/// The download loop itself stays in the main isolate — it owns the database
/// and the cookie jar. The foreground service exists purely so Android does
/// not reclaim the process the moment the app is backgrounded, and so the user
/// gets a visible, cancellable progress notification instead of silent
/// background traffic.
///
/// Two Android limits shape this. A `dataSync` service on Android 15 is capped
/// at six hours in any 24, and a boot receiver cannot start one at all — which
/// is why the queue checkpoints after every chapter and resumes on next launch
/// rather than assuming it can run unattended.
class ForegroundKeepAlive {
  ForegroundKeepAlive(this._queue);

  final DownloadManager _queue;

  bool _started = false;

  void init() {
    if (!PlatformCaps.needsForegroundService) return;

    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'novelmas_downloads',
        channelName: 'Chapter downloads',
        channelDescription:
            'Shows progress while NovelMas is downloading chapters.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );

    _queue.progress.listen(_onProgress);
  }

  Future<void> _onProgress(QueueProgress progress) async {
    if (!PlatformCaps.needsForegroundService) return;

    if (progress.running && !_started) {
      await _start(progress);
      return;
    }
    if (!progress.running && _started) {
      await stop();
      return;
    }
    if (progress.running) {
      await FlutterForegroundTask.updateService(
        notificationTitle: progress.novelTitle.isEmpty
            ? 'Downloading'
            : progress.novelTitle,
        notificationText: progress.message,
      );
    }
  }

  Future<void> _start(QueueProgress progress) async {
    try {
      final permission = await FlutterForegroundTask.checkNotificationPermission();
      if (permission != NotificationPermission.granted) {
        await FlutterForegroundTask.requestNotificationPermission();
      }
      await FlutterForegroundTask.startService(
        serviceTypes: const [ForegroundServiceTypes.dataSync],
        notificationTitle:
            progress.novelTitle.isEmpty ? 'Downloading' : progress.novelTitle,
        notificationText: progress.message,
      );
      _started = true;
    } catch (e) {
      // Losing the service is not fatal: downloads still run while the app is
      // in the foreground.
      Log.warn('foreground', 'Could not start the download service', e);
    }
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    try {
      await FlutterForegroundTask.stopService();
    } catch (e) {
      Log.warn('foreground', 'Could not stop the download service', e);
    }
  }
}

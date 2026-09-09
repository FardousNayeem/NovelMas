import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import 'app.dart';
import 'app_services.dart';
import 'core/log.dart';
import 'core/platform_caps.dart';
import 'ui/home/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Route framework and uncaught async errors into the in-app log.
  //
  // Without this they go to the console, which a user running a packaged
  // desktop build never sees — so "it just died" arrives with no evidence.
  // The Downloads screen already shows this log.
  final presentError = FlutterError.onError;
  FlutterError.onError = (details) {
    Log.error('flutter', details.exceptionAsString(), details.stack);
    presentError?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    Log.error('flutter', 'Uncaught error', '$error\n$stack');
    return true;
  };

  if (!PlatformCaps.isSupported) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: UnsupportedPlatformPage(reason: PlatformCaps.unsupportedReason),
      ),
    );
    return;
  }

  try {
    await AppServices.boot();
  } catch (e, st) {
    Log.error('app', 'Startup failed', '$e\n$st');
    runApp(_StartupFailure(error: '$e'));
    return;
  }

  runApp(const NovelMasApp());
}

/// Better than a white screen: says what broke and where the log is.
class _StartupFailure extends StatelessWidget {
  const _StartupFailure({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 44),
                  const SizedBox(height: 16),
                  Text(
                    'NovelMas could not start',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(error, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

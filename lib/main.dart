import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:eldersense/app.dart';
import 'package:eldersense/core/config/supabase_config.dart';
import 'package:eldersense/core/utils/logger.dart';
import 'package:eldersense/domain/entities/user_profile.dart';
import 'package:eldersense/firebase_options.dart';
import 'package:eldersense/presentation/viewmodels/auth_viewmodel.dart';
import 'package:eldersense/providers/service_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase (primary backend)
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  // Firebase — only for FCM push notifications
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e, st) {
    log.e('Firebase init failed', error: e, stackTrace: st);
  }

  if (!kIsWeb) await _requestStartupPermissions();

  runApp(
    const ProviderScope(
      observers: [_BootstrapObserver()],
      child: ElderSenseApp(),
    ),
  );
}

Future<void> _requestStartupPermissions() async {
  await [
    Permission.microphone,
    Permission.locationWhenInUse,
    Permission.notification,
    Permission.sensors,
  ].request();
}

class _BootstrapObserver extends ProviderObserver {
  const _BootstrapObserver();

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    if (provider != authViewModelProvider) return;
    final async = newValue;
    if (async is AsyncData<UserProfile?>) {
      final user = async.value;
      if (user != null) {
        container.read(fcmServiceProvider).initialize(userId: user.id);
      }
    }
  }
}

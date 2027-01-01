import 'dart:async';
import 'dart:io';

import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/driver/service/driver_photo_capture.dart';
import 'package:provider/provider.dart';

import 'core/local_database/app_database.dart';
import 'core/location/location_gate.dart';
import 'core/logging/app_logger.dart';
import 'core/network/extra_trusted_roots.dart';
import 'core/providers/app_lock_provider.dart';
import 'core/providers/bluetooth_weight_provider.dart';
import 'core/providers/locale_provider.dart';
import 'core/providers/network_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/image_compressor.dart';
import 'core/utils/orientation_policy.dart';
import 'features/auth/data/auth_session_storage.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/bootstrap/service/outgoing_sync_service.dart';
import 'features/bootstrap/service/bootstrap_sync_service.dart';
import 'features/live_signal/service/live_signal_service.dart';
import 'shared/widgets/network_status_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Android 7.0 does not know the server's certificate authority: add it
  // before the first HTTPS call.
  ExtraTrustedRoots.install();
  // The Arimo font (boxed table slip) is under the SIL Open Font License.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Arimo',
    ], await rootBundle.loadString('assets/font/Arimo-OFL.txt'));
  });
  // Android can terminate this process while its external camera activity is open. Recover that camera result before rebuilding the restored route.
  // Do not hold the native splash screen while a vendor camera/plugin is finishing its Android activity-result recovery. Individual photo forms await the same initialization future before claiming their result.
  unawaited(ImageCompressor.initializeLostDataRecovery());
  await AppDatabase.instance.database;

  final storedAccessToken = await AuthSessionStorage().getAccessToken();
  // The sign-in token is never written to the log (it was, at every start
  // and resume: anyone holding the log could act as that person).
  AppLogger.diagnostic(
    'APP_OPEN',
    'authenticated=${storedAccessToken?.isNotEmpty == true}',
  );

  // Initialise providers and load persisted preferences.
  final themeProvider = ThemeProvider();
  final localeProvider = LocaleProvider();
  final authProvider = AuthProvider();
  final networkProvider = NetworkProvider();
  final appLockProvider = AppLockProvider();
  final bluetoothWeightProvider = BluetoothWeightProvider.instance;
  final bootstrapSyncService = BootstrapSyncService.instance;
  // Auto sync stays on while anything is in the outbox: a change that could
  // not be sent is tried again by itself when its wait is over (30 s, 2 min,
  // 10 min, then every 30 min), and one with no wait of its own (never
  // tried, photos not up yet, refused by the server) is tried again too.
  OutgoingSyncService.instance.onRetryDue = () =>
      unawaited(bootstrapSyncService.triggerAfterLocalMutation());
  // Every sync run that ends, also one skipped for no network, arms the
  // next one while the outbox still has an entry.
  bootstrapSyncService.addListener(() {
    if (!bootstrapSyncService.isSyncing) {
      unawaited(OutgoingSyncService.instance.keepAutoSyncOn());
    }
  });

  var wasOffline = networkProvider.isOffline;
  networkProvider.addListener(() {
    final isOffline = networkProvider.isOffline;
    if (wasOffline && !isOffline) {
      unawaited(
        bootstrapSyncService.triggerBootstrap(
          trigger: BootstrapTrigger.reconnect,
        ),
      );
    }
    wasOffline = isOffline;
  });
  final liveSignal = LiveSignalService.instance;
  var syncedRevision = bootstrapSyncService.revision;
  bootstrapSyncService.addListener(() {
    if (bootstrapSyncService.sessionExpired) {
      liveSignal.disconnect();
      AppRouter.router.go(AppRoutes.login);
      return;
    }
    // After sign-in the live signal connects once the first download is in,
    // whichever role; later syncs find it connected.
    if (bootstrapSyncService.revision != syncedRevision) {
      syncedRevision = bootstrapSyncService.revision;
      unawaited(liveSignal.connect());
    }
  });

  // Portrait only, on phones and tablets.
  OrientationPolicy.apply();
  await Future.wait([
    themeProvider.loadTheme(),
    localeProvider.loadLocale(),
    appLockProvider.loadLockSetting(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: networkProvider),
        ChangeNotifierProvider.value(value: appLockProvider),
        ChangeNotifierProvider.value(value: bluetoothWeightProvider),
        ChangeNotifierProvider.value(value: bootstrapSyncService),
      ],
      child: const EerlApp(),
    ),
  );
}

/// Root widget of the EERL application.
class EerlApp extends StatefulWidget {
  const EerlApp({super.key});

  @override
  State<EerlApp> createState() => _EerlAppState();
}

class _EerlAppState extends State<EerlApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        BootstrapSyncService.instance.triggerBootstrap(
          trigger: BootstrapTrigger.appResume,
        ),
      );
      unawaited(LiveSignalService.instance.resume());
    } else if (state == AppLifecycleState.paused) {
      LiveSignalService.instance.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return MaterialApp.router(
      restorationScopeId: 'eerl-app',
      builder: (context, child) {
        // Dates (month and day names) follow the chosen language too.
        Intl.defaultLocale = Localizations.localeOf(context).languageCode;
        return DriverPhotoCaptureScope(
          // Driver / Pickup Supervisor photos: this app's in-app camera,
          // compression and recovery.
          adapter: DriverPhotoCaptureAdapter.mainApp,
          // GPS is required: the app stays behind the location page until
          // permission is granted and location is on.
          // Driver and Pickup Supervisor screens read SQLite through it.
          child: OutboundLiveScope(
            child: LocationGate(
              child: NetworkStatusOverlay(
                child: SafeAreaWrapper(child: child!),
              ),
            ),
          ),
        );
      },
      // ── App Info ─────────────────────────────────────────────────
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,

      // ── Theme ───────────────────────────────────────────────────
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,

      // ── Localization ────────────────────────────────────────────
      locale: localeProvider.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      // ── Router ──────────────────────────────────────────────────
      routerConfig: AppRouter.router,
    );
  }
}

class SafeAreaWrapper extends StatelessWidget {
  final Widget child;

  const SafeAreaWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: Platform.isAndroid ? true : false,
      top: false, // top safe area avoid kariye (AppBar handle kare che)
      child: child,
    );
  }
}

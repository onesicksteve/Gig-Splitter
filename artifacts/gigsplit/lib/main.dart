import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/constants/app_constants.dart';
import 'features/gigs/data/gig_model.dart';
import 'features/band/data/member_model.dart';
import 'providers/gig_provider.dart';
import 'providers/band_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Allow all orientations (tablets/desktop/landscape phones)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Transparent status bar — immersive feel
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Initialise Hive local storage
  await Hive.initFlutter();

  // Register type adapters (guards prevent double-registration)
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(GigAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(BandMemberAdapter());

  // Open persistent boxes
  await Future.wait([
    Hive.openBox<Gig>(AppConstants.gigsBox),
    Hive.openBox<BandMember>(AppConstants.membersBox),
  ]);

  // Initialise notification service (no-op on web)
  await NotificationService().init();

  // Initialise all providers
  final gigProvider = GigProvider();
  final bandProvider = BandProvider();
  final themeProvider = ThemeProvider();

  await Future.wait([
    gigProvider.init(),
    bandProvider.init(),
    themeProvider.init(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: gigProvider),
        ChangeNotifierProvider.value(value: bandProvider),
      ],
      child: const GigSplitApp(),
    ),
  );
}

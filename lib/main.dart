import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';

import 'core/constants/app_colors.dart';
import 'core/l10n/app_text.dart';
import 'core/l10n/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocaleController.instance.load();
  SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.logoBar,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SmartLabelApp());
}

class SmartLabelApp extends StatefulWidget {
  const SmartLabelApp({super.key});

  @override
  State<SmartLabelApp> createState() => _SmartLabelAppState();
}

class _SmartLabelAppState extends State<SmartLabelApp> {
  final _locale = LocaleController.instance;

  @override
  void initState() {
    super.initState();
    _locale.addListener(_onLocale);
  }

  @override
  void dispose() {
    _locale.removeListener(_onLocale);
    super.dispose();
  }

  void _onLocale() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartLabel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: _locale.locale,
      supportedLocales: AppText.supportedLocales,
      localizationsDelegates: const [
        AppText.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }
}

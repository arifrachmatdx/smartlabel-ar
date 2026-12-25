import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_text.dart';
import '../widgets/language_switcher.dart';
import 'home_screen.dart';
import 'panduan_screen.dart';
import 'riwayat_scan_screen.dart';
import 'scan_screen.dart';
import 'tentang_screen.dart';

/// Shell navigasi utama dengan bottom navigation Material 3.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  void _goTo(int index) {
    setState(() => _currentIndex = index);
  }

  void _openScan() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ScanScreen(
          showAppBar: false,
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final pages = <Widget>[
      HomeScreen(onNavigateToScan: _openScan),
      const PanduanScreen(showAppBar: false),
      const RiwayatScanScreen(showAppBar: false),
      const TentangScreen(showAppBar: false),
    ];

    return Scaffold(
      body: Column(
        children: [
          const SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(top: 4, right: 16, bottom: 4),
                child: LanguageSwitcher(),
              ),
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: IndexedStack(
                index: _currentIndex,
                children: pages,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _goTo,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: text.beranda,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book_rounded),
            label: text.panduan,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_rounded),
            selectedIcon: const Icon(Icons.history_rounded),
            label: text.riwayat,
          ),
          NavigationDestination(
            icon: const Icon(Icons.info_outline_rounded),
            selectedIcon: const Icon(Icons.info_rounded),
            label: text.tentang,
          ),
        ],
      ),
    );
  }
}

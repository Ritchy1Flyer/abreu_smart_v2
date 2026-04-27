import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/sensor_provider.dart';
import 'dashboard/dashboard_screen.dart';
import 'alerts/alerts_screen.dart';
import 'history/history_screen.dart';
import 'settings/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    AlertsScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<SensorProvider>().unreadCount;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.black12, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex:          _currentIndex,
          onTap:                 (i) => setState(() => _currentIndex = i),
          backgroundColor:       Colors.white,
          selectedItemColor:     AppColors.primaryBlue,
          unselectedItemColor:   Colors.grey.shade400,
          showUnselectedLabels:  true,
          type:                  BottomNavigationBarType.fixed,
          elevation:             0,
          selectedLabelStyle:    const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
          unselectedLabelStyle:  const TextStyle(fontSize: 11),
          items: [
            const BottomNavigationBarItem(
              icon:  Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_rounded),
                  if (unread > 0)
                    Positioned(
                      top: -4, right: -6,
                      child: Container(
                        padding:    const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: AppColors.dangerRed,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          unread > 9 ? '9+' : '$unread',
                          style: const TextStyle(color: Colors.white, fontSize: 9),
                        ),
                      ),
                    ),
                ],
              ),
              label: 'Alertes',
            ),
            const BottomNavigationBarItem(
              icon:  Icon(Icons.show_chart_rounded),
              label: 'Historique',
            ),
            const BottomNavigationBarItem(
              icon:  Icon(Icons.tune_rounded),
              label: 'Réglages',
            ),
          ],
        ),
      ),
    );
  }
}

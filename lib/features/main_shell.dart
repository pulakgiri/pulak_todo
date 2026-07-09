import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/routes/app_routes.dart';
import 'package:pulak_todo/features/calendar/presentation/views/calendar_view.dart';
import 'package:pulak_todo/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:pulak_todo/features/habits/presentation/views/habit_list_view.dart';
import 'package:pulak_todo/features/statistics/presentation/views/statistics_view.dart';
import 'package:pulak_todo/features/tasks/presentation/views/task_list_view.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final _pageController = PageController();

  final _pages = const [
    DashboardView(),
    TaskListView(),
    CalendarView(),
    HabitListView(),
    StatisticsView(),
  ];

  static const _labels = ['Dashboard', 'Tasks', 'Calendar', 'Habits', 'Stats'];

  static const _icons = [
    Icons.home_outlined,
    Icons.check_circle_outline,
    Icons.calendar_today_outlined,
    Icons.loop_outlined,
    Icons.bar_chart_outlined,
  ];

  static const _activeIcons = [
    Icons.home_rounded,
    Icons.check_circle_rounded,
    Icons.calendar_today_rounded,
    Icons.loop_rounded,
    Icons.bar_chart_rounded,
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTap(int i) {
    setState(() => _currentIndex = i);
    _pageController.jumpToPage(i);
  }

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();

    return Obx(() => Scaffold(
      backgroundColor: tc.bgColor,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: _pages,
          ),
          // Settings FAB overlay (bottom-right corner above nav bar)
        ],
      ),
      floatingActionButton: (_currentIndex == 0 || _currentIndex == 1)
          ? FloatingActionButton(
              onPressed: () => Get.toNamed(AppRoutes.taskCreate),
              backgroundColor: tc.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.add, size: 26),
            )
          : _currentIndex == 3
              ? FloatingActionButton(
                  onPressed: () => Get.toNamed(AppRoutes.habitCreate),
                  backgroundColor: tc.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.add, size: 26),
                )
              : null,
      bottomNavigationBar: _buildNavBar(tc),
    ));
  }

  Widget _buildNavBar(ThemeController tc) {
    return Container(
      decoration: BoxDecoration(
        color: tc.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              // Main 5 navigation tabs
              ..._labels.asMap().entries.map((e) {
                final i = e.key;
                final isActive = _currentIndex == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => _onTabTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: isActive
                            ? tc.primaryColor.withAlpha(25)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              isActive ? _activeIcons[i] : _icons[i],
                              key: ValueKey(isActive),
                              color: isActive ? tc.primaryColor : tc.subtextColor,
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 3),
                          AutoSizeText(
                            e.value,
                            style: GoogleFonts.inter(
                              color: isActive ? tc.primaryColor : tc.subtextColor,
                              fontSize: 10,
                              fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
                            ),
                            maxLines: 1,
                            minFontSize: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              // Settings icon at the end
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.settings),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.settings_outlined,
                          color: tc.subtextColor, size: 22),
                      const SizedBox(height: 3),
                      AutoSizeText(
                        'Settings',
                        style: GoogleFonts.inter(
                          color: tc.subtextColor,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        minFontSize: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

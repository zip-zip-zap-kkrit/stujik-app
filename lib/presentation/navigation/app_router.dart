import 'package:flutter/material.dart';
import 'package:flutter_schedule/presentation/navigation/app_bottom_bar.dart';
import 'package:flutter_schedule/presentation/pages/news_page.dart';
import 'package:flutter_schedule/presentation/pages/profile_page.dart';
import 'package:flutter_schedule/presentation/pages/schedule_page.dart';
import 'package:flutter_solar_icons/bold/calendar.dart';
import 'package:flutter_solar_icons/bold/feed.dart';
import 'package:flutter_solar_icons/bold/user.dart';
import 'package:flutter_solar_icons/linear/calendar.dart';
import 'package:flutter_solar_icons/linear/feed.dart';
import 'package:flutter_solar_icons/linear/user.dart';
import 'package:go_router/go_router.dart';

/// Пути приложения. Вынесены в константы, чтобы не разбрасывать строки
/// по виджетам и тестам.
abstract final class AppRoutes {
  static const String news = '/news';
  static const String schedule = '/schedule';
  static const String profile = '/profile';
}

/// Создаёт роутер приложения.
///
/// `StatefulShellRoute.indexedStack` сохраняет состояние каждой вкладки:
/// выбранная дата и группа не сбрасываются при переключении на новости.
/// Функция-фабрика (а не глобальный синглтон) нужна, чтобы в тестах можно
/// было создать независимый роутер.
GoRouter createAppRouter({String initialLocation = AppRoutes.schedule}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) {
      if (state.uri.path == '/') return AppRoutes.schedule;
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.news,
                builder: (context, state) => const NewsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.schedule,
                builder: (context, state) => const SchedulePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ошибка')),
        body: Center(child: Text('Страница не найдена: ${state.uri.path}')),
      );
    },
  );
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  static const _tabs = [
    _TabInfo(FeedLinearIcon(size: 24.0), FeedBoldIcon(size: 24.0), 'Новости'),
    _TabInfo(
      CalendarLinearIcon(size: 24.0),
      CalendarBoldIcon(size: 24.0),
      'Расписание',
    ),
    _TabInfo(UserLinearIcon(size: 24.0), UserBoldIcon(size: 24.0), 'Профиль'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomBar(
        selectedIndex: navigationShell.currentIndex,
        onSelected: (index) {
          navigationShell.goBranch(
            index,
            // Повторное нажатие на активную вкладку возвращает её к корню.
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        itemCount: _tabs.length,
        // Здесь можно вернуть любой свой виджет вместо AppBottomBarButton.
        itemBuilder: (context, index, selected, onTap) {
          final tab = _tabs[index];

          return AppBottomBarButton(
            icon: tab.icon,
            selectedIcon: tab.selectedIcon,
            label: tab.label,
            selected: selected,
            onTap: onTap,
          );
        },
      ),
    );
  }
}

class _TabInfo {
  final Widget icon;
  final Widget selectedIcon;
  final String label;

  const _TabInfo(this.icon, this.selectedIcon, this.label);
}

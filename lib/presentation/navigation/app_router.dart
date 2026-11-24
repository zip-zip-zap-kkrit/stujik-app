import 'package:flutter/material.dart';
import 'package:flutter_schedule/presentation/navigation/app_bottom_bar.dart';
import 'package:flutter_schedule/presentation/pages/news_page.dart';
import 'package:flutter_schedule/presentation/pages/profile_page.dart';
import 'package:flutter_schedule/presentation/pages/schedule_page.dart';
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
    _TabInfo(Icons.newspaper_outlined, Icons.newspaper, 'Новости'),
    _TabInfo(Icons.calendar_month_outlined, Icons.calendar_month, 'Расписание'),
    _TabInfo(Icons.person_outline, Icons.person, 'Профиль'),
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
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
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
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _TabInfo(this.icon, this.selectedIcon, this.label);
}

import 'package:flutter/material.dart';
import 'package:flutter_schedule/presentation/util/useful/animated_tap_icon.dart';

typedef AppBottomBarItemBuilder =
    Widget Function(
      BuildContext context,
      int index,
      bool selected,
      VoidCallback onTap,
    );

/// Контейнер нижней панели, повторяющий вид Material 3 `NavigationBar`.
///
/// Внутри — ряд равных слотов. Содержимое каждого слота задаёт
/// [itemBuilder], поэтому вместо стандартной [AppBottomBarButton] можно
/// вернуть любой свой виджет:
///
/// ```dart
/// itemBuilder: (context, index, selected, onTap) {
///   if (index == 1) {
///     return MyCenterButton(selected: selected, onTap: onTap);
///   }
///   return AppBottomBarButton(...);
/// }
/// ```
///
/// Контейнер сам отвечает только за фон, высоту, SafeArea и раскладку.
class AppBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Сколько слотов показать.
  final int itemCount;

  /// Что положить в каждый слот.
  ///
  /// [onTap] уже вызывает [onSelected] с нужным индексом.
  final AppBottomBarItemBuilder itemBuilder;

  /// Высота панели без учёта нижнего системного отступа.
  final double height;

  final double elevation;
  final Color? backgroundColor;

  const AppBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 80.0,
    this.elevation = 0,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: backgroundColor ?? colors.surfaceContainer,
      elevation: elevation,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var index = 0; index < itemCount; index++)
                itemBuilder(
                  context,
                  index,
                  index == selectedIndex,
                  () => onSelected(index),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Кнопка нижней панели, которая выглядит как стандартный
/// `NavigationDestination` из Material 3.
///
/// [icon] и [selectedIcon] — любые виджеты, поэтому можно использовать
/// SVG, картинки, `Badge`, аватар и т.д.
class AppBottomBarButton extends StatelessWidget {
  final Widget icon;
  final Widget? selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AppBottomBarButton({
    super.key,
    required this.icon,
    this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = selected
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;
    final labelColor = selected ? colors.onSurface : colors.onSurfaceVariant;
    final labelStyle = Theme.of(
      context,
    ).textTheme.labelMedium?.copyWith(color: labelColor);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedTapIcon(
          onTap: onTap,
          padding: EdgeInsets.zero,
          pressedScale: 0.94,
          icon: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                margin: EdgeInsets.symmetric(horizontal: 6.0),
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                width: 96.0,
                height: 64.0,
                decoration: BoxDecoration(
                  color: selected
                      ? colors.secondaryContainer
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconTheme(
                      data: IconThemeData(size: 24.0, color: iconColor),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: selected
                              ? KeyedSubtree(
                                  key: const ValueKey('selected'),
                                  child: selectedIcon ?? icon,
                                )
                              : KeyedSubtree(
                                  key: const ValueKey('unselected'),
                                  child: icon,
                                ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style:
                            labelStyle ??
                            TextStyle(fontSize: 12.0, color: labelColor),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

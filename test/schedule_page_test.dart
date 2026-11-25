import 'package:flutter/material.dart';
import 'package:flutter_schedule/presentation/util/date/date_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/fakes.dart';

void main() {
  testWidgets('shows schedule with note', (tester) async {
    await tester.pumpWidget(
      buildSchedulePageTestApp(FakeLessonsRepo.success([sampleLesson()])),
    );
    await tester.pumpAndSettle();

    expect(find.text('Основы проектной деятельности'), findsOneWidget);
    expect(find.text('401'), findsOneWidget);
    expect(find.text('Подготовить доклад'), findsOneWidget);
  });

  testWidgets('handles 404 and offers latest date', (tester) async {
    await tester.pumpWidget(
      buildSchedulePageTestApp(FakeLessonsRepo.notFound('2000-01-03')),
    );
    await tester.pumpAndSettle();

    expect(find.text('На эту дату расписания пока нет'), findsOneWidget);
    expect(find.text('Открыть 03.01'), findsWidgets);
  });

  testWidgets('opens filter picker with groups', (tester) async {
    await tester.pumpWidget(
      buildSchedulePageTestApp(FakeLessonsRepo.success(const [])),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byTooltip('Выбрать группу, преподавателя или кабинет'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Выбор · Группа'), findsOneWidget);
    expect(find.text('9ПР-2.25'), findsWidgets);
  });

  testWidgets('schedule scrolls above the date picker sheet', (tester) async {
    await tester.pumpWidget(
      buildSchedulePageTestApp(FakeLessonsRepo.success(sampleLessons(20))),
    );
    await tester.pumpAndSettle();

    final listFinder = find.byType(ListView);
    expect(listFinder, findsOneWidget);

    await tester.drag(listFinder, const Offset(0, -4000));
    await tester.pumpAndSettle();

    final sheetRect = tester.getRect(find.byType(DatePicker));
    final lastLessonRect = tester.getRect(find.text('Пара 20'));

    expect(lastLessonRect.bottom, lessThanOrEqualTo(sheetRect.top));
  });

  testWidgets('drag up opens favorites and filter tabs', (tester) async {
    await tester.pumpWidget(
      buildSchedulePageTestApp(FakeLessonsRepo.success([sampleLesson()])),
    );
    await tester.pumpAndSettle();

    expect(find.text('Избранное'), findsNothing);

    await tester.drag(find.byType(DatePicker), const Offset(0, -80));
    await tester.pumpAndSettle();

    expect(find.text('Избранное'), findsOneWidget);
    expect(find.text('Группы'), findsOneWidget);
  });

  testWidgets('adds favorite and selects another group', (tester) async {
    await tester.pumpWidget(
      buildSchedulePageTestApp(FakeLessonsRepo.success([sampleLesson()])),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Избранное и фильтры'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Добавить в избранное'));
    await tester.pumpAndSettle();

    expect(find.byType(InputChip), findsOneWidget);
    expect(find.byTooltip('Убрать из избранного'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '9АБД-1.25П'));
    await tester.pumpAndSettle();

    expect(find.text('9АБД-1.25П'), findsOneWidget);
    expect(find.text('Избранное'), findsNothing);
  });

  testWidgets('switches filter type tabs', (tester) async {
    await tester.pumpWidget(
      buildSchedulePageTestApp(FakeLessonsRepo.success([sampleLesson()])),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Избранное и фильтры'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Преподаватели'));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ChoiceChip, 'Тестовый преподаватель'),
      findsOneWidget,
    );

    await tester.tap(find.text('Кабинеты'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Тестовый кабинет'), findsOneWidget);
  });
}

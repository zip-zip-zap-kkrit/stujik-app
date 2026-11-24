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
}

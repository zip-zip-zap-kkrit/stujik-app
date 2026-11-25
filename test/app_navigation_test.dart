import 'package:flutter_test/flutter_test.dart';
import 'support/fakes.dart';

void main() {
  testWidgets('bottom navigation switches tabs and keeps schedule state', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildRoutedTestApp(FakeLessonsRepo.success([sampleLesson()])),
    );
    await tester.pumpAndSettle();

    // Стартовая вкладка — расписание.
    expect(find.text('Основы проектной деятельности'), findsOneWidget);
    expect(find.text('Новости'), findsOneWidget);
    expect(find.text('Расписание'), findsWidgets);
    expect(find.text('Профиль'), findsOneWidget);

    await tester.tap(find.text('Новости'));
    await tester.pumpAndSettle();
    expect(find.text('Новостей пока нет'), findsOneWidget);

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    expect(find.text('Гость'), findsOneWidget);
    expect(find.text('Сервер'), findsOneWidget);

    // Возврат на расписание: состояние вкладки сохранено.
    await tester.tap(find.text('Расписание').last);
    await tester.pumpAndSettle();
    expect(find.text('Основы проектной деятельности'), findsOneWidget);
  });
}

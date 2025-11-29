
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro_app/main.dart';

void main() {
  testWidgets('Pomodoro timer loads correctly', (WidgetTester tester) async {
    // Build the Pomodoro app and trigger a frame.
    await tester.pumpWidget(const PomodoroApp());

    // Check if the title is visible.
    expect(find.text('Work Time 🍅'), findsOneWidget);

    // Check if the Start button appears.
    expect(find.text('Start'), findsOneWidget);

    // Check if the Reset button appears.
    expect(find.text('Reset'), findsOneWidget);
  });
}

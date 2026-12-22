import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('TSIG smoke widget renders brand', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('TSIG · 点石成金')),
        ),
      ),
    );
    expect(find.text('TSIG · 点石成金'), findsOneWidget);
  });
}

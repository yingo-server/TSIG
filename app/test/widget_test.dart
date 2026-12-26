import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsig/surface/view/theme.dart';

void main() {
  testWidgets('MD3E theme renders text with Material 3 Expressive tokens', (tester) async {
    final theme = buildTsigTheme(brightness: Brightness.light);
    expect(theme.colorScheme.primary.toARGB32(), isNot(0));
    expect(theme.textTheme.titleMediumEmphasized, isNotNull);
    await tester.pumpWidget(
      Theme(
        data: theme,
        child: const Material(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: Text('TSIG · 点石成金')),
          ),
        ),
      ),
    );
    expect(find.text('TSIG · 点石成金'), findsOneWidget);
  });
}

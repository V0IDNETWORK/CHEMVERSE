import 'package:chemverse/app/chemverse_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CHEMVERSE application shell renders its loading state', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: ChemverseApp()));

    expect(find.text('CHEMVERSE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

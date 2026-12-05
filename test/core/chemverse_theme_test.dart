import 'package:chemverse/core/theme/chemverse_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('amber warning accent is part of the shared theme palette', () {
    expect(ChemverseTheme.amber, const Color(0xFFFFC66D));
  });
}

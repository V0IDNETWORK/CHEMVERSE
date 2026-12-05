#!/usr/bin/env python3
"""Runtime-independent structural audit for the CHEMVERSE Dart source tree.

This is a source hygiene check, not a Dart parser or substitute for flutter analyze.
"""
from __future__ import annotations
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DART_ROOTS = (ROOT / 'lib', ROOT / 'test')
PAIRS = {')': '(', ']': '[', '}': '{'}


def scan_dart(path: Path) -> list[str]:
    source = path.read_text(encoding='utf-8')
    stack: list[tuple[str, int]] = []
    errors: list[str] = []
    i = 0
    line = 1
    state = 'code'
    quote = ''
    triple = False
    raw = False
    block_depth = 0
    while i < len(source):
        ch = source[i]
        nxt = source[i + 1] if i + 1 < len(source) else ''
        if ch == '\n':
            line += 1
        if state == 'line_comment':
            if ch == '\n':
                state = 'code'
            i += 1
            continue
        if state == 'block_comment':
            if ch == '/' and nxt == '*':
                block_depth += 1
                i += 2
                continue
            if ch == '*' and nxt == '/':
                block_depth -= 1
                i += 2
                if block_depth == 0:
                    state = 'code'
                continue
            i += 1
            continue
        if state == 'string':
            if not raw and ch == '\\':
                if nxt == '\n':
                    line += 1
                i += 2
                continue
            if triple:
                if source.startswith(quote * 3, i):
                    i += 3
                    state = 'code'
                    continue
            elif ch == quote:
                i += 1
                state = 'code'
                continue
            i += 1
            continue

        # Code state.
        if ch == '/' and nxt == '/':
            state = 'line_comment'
            i += 2
            continue
        if ch == '/' and nxt == '*':
            state = 'block_comment'
            block_depth = 1
            i += 2
            continue
        if ch in ('r', 'R') and nxt in ('"', "'"):
            raw = True
            quote = nxt
            triple = source.startswith(nxt * 3, i + 1)
            state = 'string'
            i += 4 if triple else 2
            continue
        if ch in ('"', "'"):
            raw = False
            quote = ch
            triple = source.startswith(ch * 3, i)
            state = 'string'
            i += 3 if triple else 1
            continue
        if ch in '([{':
            stack.append((ch, line))
        elif ch in ')]}':
            if not stack or stack[-1][0] != PAIRS[ch]:
                errors.append(f'{line}: unexpected {ch}')
            else:
                stack.pop()
        i += 1

    if state == 'string':
        errors.append(f'{line}: unterminated string literal')
    elif state == 'block_comment':
        errors.append(f'{line}: unterminated block comment')
    for opener, open_line in reversed(stack):
        errors.append(f'{open_line}: unclosed {opener}')
    return errors


def main() -> int:
    dart_files = [path for folder in DART_ROOTS for path in folder.rglob('*.dart')]
    failures: list[str] = []
    for path in dart_files:
        failures.extend(f'{path.relative_to(ROOT)}: {error}' for error in scan_dart(path))

    import_pattern = re.compile(r"(?:import|export|part)\s+['\"]([^'\"]+)['\"]")
    legacy_material_imports = 0
    legacy_localization_imports = 0
    checked_imports = 0
    for path in dart_files:
        text = path.read_text(encoding='utf-8')
        legacy_material_imports += text.count("package:flutter/material.dart")
        legacy_localization_imports += text.count("package:flutter_localizations/flutter_localizations.dart")
        import_lines = re.findall(r"^(?:import|export)\s+['\"]([^'\"]+)['\"]", text, re.MULTILINE)
        import_keys = [
            (0, specifier) if specifier.startswith('dart:')
            else (1, specifier) if specifier.startswith('package:')
            else (2, specifier)
            for specifier in import_lines
        ]
        if import_keys != sorted(import_keys):
            failures.append(f'{path.relative_to(ROOT)}: import directives are not ordered')
        for specifier in import_pattern.findall(text):
            if specifier.startswith('.'):
                checked_imports += 1
                target = (path.parent / specifier).resolve()
                generated_paths = {
                    'app_localizations.dart',
                    'app_database.g.dart',
                }
                if not target.exists() and target.name not in generated_paths:
                    failures.append(
                        f'{path.relative_to(ROOT)}: unresolved relative import/part {specifier}'
                    )

    if legacy_material_imports:
        failures.append(f'Legacy Flutter Material imports remain: {legacy_material_imports}')
    if legacy_localization_imports:
        failures.append(f'Legacy flutter_localizations imports remain in app/test source: {legacy_localization_imports}')

    pubspec_text = (ROOT / 'pubspec.yaml').read_text(encoding='utf-8')
    if not re.search(r'^\s*material_ui:\s*\^1\.12\.0\s*$', pubspec_text, re.MULTILINE):
        failures.append('pubspec.yaml must depend on material_ui ^1.12.0')
    l10n_text = (ROOT / 'l10n.yaml').read_text(encoding='utf-8')
    if "header: '// ignore_for_file: deprecated_member_use'" not in l10n_text:
        failures.append('l10n.yaml is missing the Flutter 3.50 generated-file deprecation header')
    app_text = (ROOT / 'lib/app/chemverse_app.dart').read_text(encoding='utf-8')
    if '...GlobalMaterialLocalizations.delegates' not in app_text:
        failures.append('App must use material_ui GlobalMaterialLocalizations.delegates')
    workflow_text = (ROOT / '.github/workflows/flutter-ci.yml').read_text(encoding='utf-8')
    if "flutter-version: '3.50.1'" not in workflow_text:
        failures.append('CI must use the reviewed Flutter 3.50.1 / Dart 3.14.0 toolchain')

    fa_arb = json.loads((ROOT / 'lib/l10n/app_fa.arb').read_text(encoding='utf-8'))
    en_arb = json.loads((ROOT / 'lib/l10n/app_en.arb').read_text(encoding='utf-8'))
    fa_keys = {key for key in fa_arb if not key.startswith('@')}
    en_keys = {key for key in en_arb if not key.startswith('@')}
    if fa_keys != en_keys:
        failures.append(
            f'ARB key mismatch: fa-only={sorted(fa_keys - en_keys)}, en-only={sorted(en_keys - fa_keys)}'
        )

    # Ensure every formatted string declares exactly the same placeholders in
    # both locales; this catches runtime generation errors before Flutter CI.
    placeholder_pattern = re.compile(r'{([A-Za-z][A-Za-z0-9_]*)}')
    for key in sorted(en_keys & fa_keys):
        en_placeholders = set(placeholder_pattern.findall(en_arb[key]))
        fa_placeholders = set(placeholder_pattern.findall(fa_arb[key]))
        en_metadata = set(en_arb.get('@' + key, {}).get('placeholders', {}))
        fa_metadata = set(fa_arb.get('@' + key, {}).get('placeholders', {}))
        if en_placeholders != en_metadata:
            failures.append(
                f'app_en.arb: placeholder metadata mismatch for {key}: '
                f'text={sorted(en_placeholders)}, metadata={sorted(en_metadata)}'
            )
        if fa_placeholders != fa_metadata:
            failures.append(
                f'app_fa.arb: placeholder metadata mismatch for {key}: '
                f'text={sorted(fa_placeholders)}, metadata={sorted(fa_metadata)}'
            )
        if en_metadata != fa_metadata:
            failures.append(
                f'ARB placeholder mismatch for {key}: '
                f'en={sorted(en_metadata)}, fa={sorted(fa_metadata)}'
            )

    localization_refs = set()
    for path in DART_ROOTS[0].rglob('*.dart'):
        localization_refs.update(
            re.findall(r'\blocalization\.([A-Za-z][A-Za-z0-9_]*)',
                       path.read_text(encoding='utf-8'))
        )
    unknown_localization_refs = localization_refs - en_keys
    if unknown_localization_refs:
        failures.append(
            f'Code references missing ARB keys: {sorted(unknown_localization_refs)}'
        )

    element_data = json.loads((ROOT / 'assets/data/elements.json').read_text(encoding='utf-8'))
    if not (ROOT / 'assets/data/elements.json').exists():
        failures.append('Missing element seed asset')
    print(f'Dart files scanned: {len(dart_files)}')
    print(f'Legacy Material/localization imports: {legacy_material_imports}/{legacy_localization_imports}')
    print('Standalone material_ui dependency/delegates and gen-l10n header: checked')
    print(f'Relative imports/parts checked: {checked_imports}')
    print(f'Persian/English ARB keys: {len(fa_keys)} / {len(en_keys)}')
    print('ARB placeholder parity and localization references: checked')
    print(f'Element records in JSON: {len(element_data.get("elements", []))}')
    if failures:
        print('FAILURES:')
        for failure in failures:
            print(f' - {failure}')
        return 1
    print('Structural source audit: PASS')
    return 0


if __name__ == '__main__':
    sys.exit(main())

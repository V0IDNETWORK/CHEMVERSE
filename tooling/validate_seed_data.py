#!/usr/bin/env python3
"""Runtime-independent sanity checks for the committed element seed data.

These checks do not replace `flutter test`; they validate the JSON dataset in
this environment where the Flutter/Dart SDK is unavailable.
"""
from __future__ import annotations
import json
import re
import unittest
from decimal import Decimal
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = json.loads((ROOT / 'assets/data/elements.json').read_text(encoding='utf-8'))
ELEMENTS = DATA['elements']

class SeedDataTests(unittest.TestCase):
    def test_exactly_118_elements_in_atomic_number_order(self):
        self.assertEqual(len(ELEMENTS), 118)
        self.assertEqual([e['atomicNumber'] for e in ELEMENTS], list(range(1, 119)))

    def test_symbols_and_names_are_unique(self):
        self.assertEqual(len({e['symbol'] for e in ELEMENTS}), 118)
        self.assertEqual(len({e['name'] for e in ELEMENTS}), 118)

    def test_required_names_categories_and_blocks(self):
        categories = {
            'Alkali metal', 'Alkaline earth metal', 'Transition metal',
            'Post-transition metal', 'Metalloid', 'Nonmetal', 'Halogen',
            'Noble gas', 'Lanthanide', 'Actinide',
        }
        for element in ELEMENTS:
            self.assertTrue(element['name'].strip(), element['symbol'])
            self.assertTrue(element['nameFa'].strip(), element['symbol'])
            self.assertIn(element['block'], {'s', 'p', 'd', 'f'}, element['symbol'])
            self.assertIn(element['category'], categories, element['symbol'])
            if element['category'] in {'Lanthanide', 'Actinide'} and element['atomicNumber'] not in {57, 89}:
                if element['atomicNumber'] not in {57, 89}:
                    self.assertEqual(element['block'], 'f', element['symbol'])

    def test_group_period_and_f_block_metadata(self):
        for element in ELEMENTS:
            group = element['group']
            if group is None:
                if element['atomicNumber'] not in {57, 89}:
                    self.assertEqual(element['block'], 'f', element['symbol'])
            else:
                self.assertTrue(1 <= group <= 18, element['symbol'])
            self.assertTrue(1 <= element['period'] <= 7, element['symbol'])

    def test_declared_nonmetal_scheme_is_derived_from_categories(self):
        nonmetal_categories = {'Nonmetal', 'Halogen', 'Noble gas'}
        nonmetals = [e for e in ELEMENTS if e['category'] in nonmetal_categories]
        metalloids = [e for e in ELEMENTS if e['category'] == 'Metalloid']
        metals = [e for e in ELEMENTS if e['category'] not in nonmetal_categories | {'Metalloid'}]
        self.assertEqual(len(nonmetals), 20)
        self.assertEqual(len(metalloids), 7)
        self.assertEqual(len(metals), 91)
        self.assertEqual(len(nonmetals) + len(metalloids) + len(metals), 118)

    def test_dataset_metadata_and_sources_are_present(self):
        self.assertTrue(DATA['datasetVersion'])
        self.assertTrue(DATA['updatedAt'])
        self.assertGreaterEqual(len(DATA['sources']), 2)
        self.assertTrue(DATA['classificationScheme'])
        self.assertIn('group 3', DATA['classificationNote'])
        for source in DATA['sources']:
            self.assertTrue(source['name'].strip())
            self.assertTrue(source['url'].startswith('https://'))

    def test_table_cells_are_unique_and_within_layout(self):
        cells = [(e['tableRow'], e['tableColumn']) for e in ELEMENTS]
        self.assertEqual(len(set(cells)), 118)
        self.assertTrue(all(1 <= row <= 9 and 1 <= col <= 18 for row, col in cells))

    def test_true_periods_are_one_to_seven(self):
        self.assertTrue(all(1 <= e['period'] <= 7 for e in ELEMENTS))

    def test_lanthanoid_and_actinoid_rows_align_to_groups_4_through_17(self):
        by_symbol = {e['symbol']: e for e in ELEMENTS}
        self.assertEqual((by_symbol['La']['tableRow'], by_symbol['La']['tableColumn']), (6, 3))
        self.assertEqual(by_symbol['La']['block'], 'd')
        self.assertEqual((by_symbol['Ac']['tableRow'], by_symbol['Ac']['tableColumn']), (7, 3))
        self.assertEqual(by_symbol['Ac']['block'], 'd')
        self.assertEqual((by_symbol['Ce']['tableRow'], by_symbol['Ce']['tableColumn']), (8, 4))
        self.assertEqual((by_symbol['Lu']['tableRow'], by_symbol['Lu']['tableColumn']), (8, 17))
        self.assertEqual((by_symbol['Th']['tableRow'], by_symbol['Th']['tableColumn']), (9, 4))
        self.assertEqual((by_symbol['Lr']['tableRow'], by_symbol['Lr']['tableColumn']), (9, 17))

    def test_weight_and_missing_value_semantics(self):
        for element in ELEMENTS:
            mass = element['standardAtomicWeight']
            uncertainty = element['standardAtomicWeightUncertainty']
            if mass is None:
                self.assertIsNone(uncertainty, element['symbol'])
                self.assertIsNotNone(element['representativeNuclideMassNumber'], element['symbol'])
                self.assertIsNone(element['massSource'], element['symbol'])
                self.assertIsNone(element['massSourceUrl'], element['symbol'])
                self.assertIsNone(element['massRetrievedAt'], element['symbol'])
                self.assertTrue(element['nuclideNumberSourceUrl'], element['symbol'])
                self.assertTrue(element['nuclideNumberEditionDate'], element['symbol'])
            else:
                self.assertIsNotNone(uncertainty, element['symbol'])
                self.assertGreater(Decimal(mass), 0, element['symbol'])
                self.assertGreaterEqual(Decimal(uncertainty), 0, element['symbol'])
                self.assertEqual(element['massSource'], 'CIAAW Standard Atomic Weights 2024')
                self.assertEqual(element['massSourceUrl'], 'https://ciaaw.org/abridged-atomic-weights.htm')
                self.assertEqual(element['massRetrievedAt'], DATA['updatedAt'])

    def test_spot_values_and_2024_revisions(self):
        by_symbol = {e['symbol']: e for e in ELEMENTS}
        self.assertEqual(by_symbol['H']['standardAtomicWeight'], '1.0080')
        self.assertEqual(by_symbol['O']['standardAtomicWeight'], '15.999')
        self.assertEqual(by_symbol['Zr']['standardAtomicWeight'], '91.222')
        self.assertEqual(by_symbol['Gd']['standardAtomicWeight'], '157.25')
        self.assertEqual(by_symbol['Lu']['standardAtomicWeight'], '174.97')
        self.assertIsNone(by_symbol['Tc']['standardAtomicWeight'])
        self.assertEqual(by_symbol['Tc']['representativeNuclideMassNumber'], 97)

    def test_nominal_mass_calculations_use_decimal_values(self):
        by_symbol = {e['symbol']: e for e in ELEMENTS}
        water = 2 * Decimal(by_symbol['H']['standardAtomicWeight']) + Decimal(by_symbol['O']['standardAtomicWeight'])
        calcium_hydroxide = Decimal(by_symbol['Ca']['standardAtomicWeight']) + 2 * Decimal(by_symbol['O']['standardAtomicWeight']) + 2 * Decimal(by_symbol['H']['standardAtomicWeight'])
        self.assertEqual(water, Decimal('18.0150'))
        self.assertEqual(calcium_hydroxide, Decimal('74.0920'))

if __name__ == '__main__':
    unittest.main(verbosity=2)

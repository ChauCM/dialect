@TestOn('vm')
library;

import 'package:dialect/arb/arb_file.dart';
import 'package:dialect/checks/rule.dart';
import 'package:dialect/checks/structural/plural_hash.dart';
import 'package:test/test.dart';

import '../_helpers.dart';

const _source = '{count, plural, =1{1 item} other{{count} items}}';

void main() {
  group('PluralHashRule', () {
    test('flags # in a plural branch of any locale', () {
      final p = project(
        targetLocales: ['fr', 'es'],
        source: arb(
          locale: 'en',
          entries: [ArbEntry(key: 'items', value: _source)],
        ),
        translations: {
          'fr': arb(
            locale: 'fr',
            entries: [
              ArbEntry(
                key: 'items',
                value: '{count, plural, one{# objet} other{{count} objets}}',
              ),
            ],
          ),
          'es': arb(
            locale: 'es',
            entries: [
              ArbEntry(
                key: 'items',
                value:
                    '{count, plural, one{{count} objeto} other{{count} objetos}}',
              ),
            ],
          ),
        },
      );
      final issues = const PluralHashRule().run(p);
      expect(issues, hasLength(1));
      expect(issues.first.severity, IssueSeverity.error);
      expect(issues.first.locale, 'fr');
      expect(issues.first.message, contains('count/one'));
    });

    test('flags # in a nested select branch, in the source', () {
      final p = project(
        targetLocales: ['fr'],
        source: arb(
          locale: 'en',
          entries: [
            ArbEntry(
              key: 'items',
              value:
                  '{count, plural, other{{kind, select, a{# a} other{# b}}}}',
            ),
          ],
        ),
        translations: {'fr': arb(locale: 'fr')},
      );
      final issues = const PluralHashRule().run(p);
      expect(issues, hasLength(1));
      expect(issues.first.locale, isNull);
    });

    test('passes a quoted # and a # outside any plural', () {
      final p = project(
        targetLocales: ['fr'],
        source: arb(
          locale: 'en',
          entries: [ArbEntry(key: 'items', value: _source)],
        ),
        translations: {
          'fr': arb(
            locale: 'fr',
            entries: [
              ArbEntry(
                key: 'items',
                value: "{count, plural, one{'#'{count}} other{{count} objets}}",
              ),
              ArbEntry(key: 'tag', value: 'Salon #1'),
            ],
          ),
        },
      );
      expect(const PluralHashRule().run(p), isEmpty);
    });
  });
}

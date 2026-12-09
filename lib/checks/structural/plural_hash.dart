import '../../arb/arb_file.dart';
import '../../arb/icu_message.dart';
import '../../project/dialect_project.dart';
import '../rule.dart';

/// No plural or selectordinal branch writes `#`, in the source or in any
/// locale.
///
/// ICU reads `#` as the formatted count, but Flutter's `gen-l10n` does not
/// substitute it: the app prints the character, so `one{# mot}` shows
/// "# mot". The branch has to write the plural's own placeholder (`{count}`).
class PluralHashRule extends Rule {
  const PluralHashRule();

  @override
  String get name => 'plural_hash';

  @override
  IssueSeverity get defaultSeverity => IssueSeverity.error;

  @override
  List<Issue> run(DialectProject project) {
    final issues = <Issue>[];
    void scan(ArbFile arb, String? locale) {
      for (final entry in arb.entries) {
        final hashed = IcuMessage.pluralHashBranches(entry.value);
        if (hashed.isEmpty) continue;
        issues.add(
          Issue(
            severity: defaultSeverity,
            ruleName: name,
            message:
                'Plural for key `${entry.key}` writes `#` in '
                '${hashed.map((b) => "`$b`").join(", ")}.',
            locale: locale,
            key: entry.key,
            file: arb.sourcePath,
            line: arb.entryLines[entry.key],
            hint:
                "Flutter's gen-l10n prints `#` as a character. Write the "
                "plural's own placeholder, for example `{count}`, in every "
                'branch that shows the number.',
          ),
        );
      }
    }

    scan(project.source, null);
    for (final entry in project.translations.entries) {
      scan(entry.value, entry.key);
    }
    return issues;
  }
}

import 'package:aog_hymns_app/core/models/lyric.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Lyric.cleanAuthorForDisplay', () {
    test('strips parenthetical year and trailing commas', () {
      expect(
        Lyric.cleanAuthorForDisplay('Augustus M. Toplady, (1891)'),
        'Augustus M. Toplady',
      );
      expect(
        Lyric.cleanAuthorForDisplay('A.Humbert, Eden Reeder Latta, (1881)'),
        'A.Humbert, Eden Reeder Latta',
      );
    });

    test('strips year paren and leftover in', () {
      expect(
        Lyric.cleanAuthorForDisplay('Elisha A. Hoffman in (1878)'),
        'Elisha A. Hoffman',
      );
    });

    test('strips mid-author year range parentheses', () {
      expect(
        Lyric.cleanAuthorForDisplay(
          'Mlle Amélie Humbert (1851 - 1936), J. Mac Granahan',
        ),
        'Mlle Amélie Humbert, J. Mac Granahan',
      );
    });

    test('leaves plain authors unchanged', () {
      expect(Lyric.cleanAuthorForDisplay('Fanny J. Crosby'), 'Fanny J. Crosby');
    });
  });
}

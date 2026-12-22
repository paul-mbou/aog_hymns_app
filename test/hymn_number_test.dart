import 'package:aog_hymns_app/core/utils/hymn_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('HymnNumber.compare sorts numbered hymns', () {
    expect(HymnNumber.compare('41', '41a'), lessThan(0));
    expect(HymnNumber.compare('41a', '41b'), lessThan(0));
    expect(HymnNumber.compare('41b', '42'), lessThan(0));
  });
}

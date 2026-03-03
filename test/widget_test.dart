import 'package:flutter_test/flutter_test.dart';

import 'package:trackmyhobby/utils/app_date.dart';

void main() {
  test('storage key is day-precise', () {
    final date = DateTime(2026, 3, 3, 23, 59);
    expect(AppDate.storageKey(date), '2026-03-03');
  });
}

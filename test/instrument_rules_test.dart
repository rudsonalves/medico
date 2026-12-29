import 'package:flutter_test/flutter_test.dart';
import 'package:medico/domain/game/instrument_rules.dart';

void main() {
  test('instrument copies score by distinct type insertion order', () {
    final instruments = [1, 2, 2, 3, 4, 4, 4];
    expect(InstrumentRules.counts(instruments), [1, 2, 1, 3, 0, 0, 0]);
    expect(InstrumentRules.orderedTypes(instruments), [1, 2, 3, 4]);
    expect(InstrumentRules.prestige(instruments), 8);
    expect(InstrumentRules.prestige([...instruments, 2]), 9);
  });
}

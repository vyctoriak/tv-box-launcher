import 'package:flutter_test/flutter_test.dart';
import 'package:launcher_maria/greeting.dart';

void main() {
  test('greeting follows the time of day', () {
    expect(
      greetingFor(DateTime(2026, 12, 8, 4, 59)),
      'Boa noite, Maria Auxiliadora!',
    );
    expect(
      greetingFor(DateTime(2026, 12, 8, 5)),
      'Bom dia, Maria Auxiliadora!',
    );
    expect(
      greetingFor(DateTime(2026, 12, 8, 12)),
      'Boa tarde, Maria Auxiliadora!',
    );
    expect(
      greetingFor(DateTime(2026, 12, 8, 18)),
      'Boa noite, Maria Auxiliadora!',
    );
  });

  test('date and clock in pt-BR', () {
    expect(dateLine(DateTime(2026, 12, 8)), 'terça-feira, 8 de dezembro');
    expect(dateLine(DateTime(2026, 3, 1)), 'domingo, 1 de março');
    expect(clockText(DateTime(2026, 12, 8, 9, 5)), '09:05');
  });
}

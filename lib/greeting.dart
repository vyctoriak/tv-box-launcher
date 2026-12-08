/// Portuguese (pt-BR) date and greeting texts, without pulling in `intl`.
library;

const personName = 'Maria Auxiliadora';

const _weekdays = [
  'segunda-feira',
  'terça-feira',
  'quarta-feira',
  'quinta-feira',
  'sexta-feira',
  'sábado',
  'domingo',
];

const _months = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// "Bom dia" from 5h, "Boa tarde" from 12h, "Boa noite" from 18h.
String greetingFor(DateTime now) {
  final h = now.hour;
  final period = h >= 5 && h < 12
      ? 'Bom dia'
      : h >= 12 && h < 18
          ? 'Boa tarde'
          : 'Boa noite';
  return '$period, $personName!';
}

/// e.g. "terça-feira, 8 de dezembro".
String dateLine(DateTime now) =>
    '${_weekdays[now.weekday - 1]}, ${now.day} de ${_months[now.month - 1]}';

/// 24h clock, e.g. "09:05".
String clockText(DateTime now) =>
    '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

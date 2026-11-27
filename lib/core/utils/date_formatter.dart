import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _brDate = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');

  static String formatBr(DateTime date) => _brDate.format(date);

  static String toIsoDate(DateTime date) => _isoDate.format(date);

  static DateTime parseIsoDate(String value) {
    final parts = value.split('T').first.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static DateTime todayOnly() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static String weekdayLabel(int? weekday) {
    const names = {
      1: 'Segunda-feira',
      2: 'Terça-feira',
      3: 'Quarta-feira',
      4: 'Quinta-feira',
      5: 'Sexta-feira',
      6: 'Sábado',
      7: 'Domingo',
    };
    return names[weekday] ?? 'Não definido';
  }
}

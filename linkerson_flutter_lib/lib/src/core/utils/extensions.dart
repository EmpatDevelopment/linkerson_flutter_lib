import 'package:intl/intl.dart';

final DateFormat _baseDateFormat = DateFormat('yyyy-MM-dd');
final DateFormat _baseTime = DateFormat('HH:mm:ss');

extension LinkersonDateTimeFormatting on DateTime {
  String toBaseDate() => _baseDateFormat.format(this);
  String toBaseTime() => _baseTime.format(this);
}

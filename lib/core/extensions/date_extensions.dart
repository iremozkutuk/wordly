extension CalendarDate on DateTime {
  String get dateKey =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  int get civilDay =>
      DateTime.utc(year, month, day).difference(DateTime.utc(2024)).inDays;
}

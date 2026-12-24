typedef DateSpan = ({DateTime start, DateTime end});

/// عطلة نهاية الأسبوع بسوريا: الجمعة والسبت. لو اليوم ضمنها تُعاد الحالية.
DateSpan upcomingWeekend(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  if (today.weekday == DateTime.saturday) return (start: today, end: today);
  final toFriday = (DateTime.friday - today.weekday) % DateTime.daysPerWeek;
  final friday = DateTime(today.year, today.month, today.day + toFriday);
  return (start: friday, end: DateTime(friday.year, friday.month, friday.day + 1));
}

/// سبعة أيام تبدأ من اليوم.
DateSpan nextSevenDays(DateTime now) => (
  start: DateTime(now.year, now.month, now.day),
  end: DateTime(now.year, now.month, now.day + 6),
);

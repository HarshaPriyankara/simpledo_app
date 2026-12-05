int _seq = 0;

/// Unique id for tasks, projects and notes.
String newId() => '${DateTime.now().microsecondsSinceEpoch}_${_seq++}';

/// 06:10 AM
String formatTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  final p = t.hour >= 12 ? 'PM' : 'AM';
  return '${h.toString().padLeft(2, '0')}:$m $p';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Dec 4
String formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

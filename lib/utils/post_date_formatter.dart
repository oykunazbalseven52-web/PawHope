/// Compact local dates for shelter news without a localization dependency.
class PostDateFormatter {
  PostDateFormatter._();
  static String format(DateTime date, {DateTime? now}) {
    final today = (now ?? DateTime.now()).toLocal();
    final local = date.toLocal();
    if (today.year == local.year &&
        today.month == local.month &&
        today.day == local.day) {
      return 'Today';
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${local.day} ${months[local.month - 1]}';
  }
}

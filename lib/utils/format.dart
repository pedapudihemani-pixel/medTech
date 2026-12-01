const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// Formats an amount in Indian rupees using lakh/crore digit grouping, e.g. ₹12,50,000.
String formatInr(num value) {
  final negative = value < 0;
  var digits = value.abs().round().toString();
  if (digits.length > 3) {
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    digits = '${groups.join(',')},$lastThree';
  }
  return '${negative ? '-' : ''}₹$digits';
}

/// e.g. 5 Nov 2026
String formatDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';

/// e.g. 5 Nov, 14:05
String formatDateTime(DateTime date) {
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  return '${date.day} ${_months[date.month - 1]}, $hh:$mm';
}


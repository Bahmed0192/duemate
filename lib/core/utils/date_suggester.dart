class DateSuggester {
  static DateTime suggestNextFollowUp(int daysOverdue) {
    final now = DateTime.now();
    if (daysOverdue < 7) {
      return now.add(const Duration(days: 2));
    } else if (daysOverdue <= 30) {
      return now.add(const Duration(days: 1));
    } else {
      return now; // Today
    }
  }
}

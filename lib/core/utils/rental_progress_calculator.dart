/// Computed rental period timing and progress derived strictly from server dates.
class RentalProgressResult {
  final String statusText;
  final String dueInText;
  final double progress;
  final bool urgent;
  final bool hasDueDate;

  const RentalProgressResult({
    required this.statusText,
    required this.dueInText,
    required this.progress,
    required this.urgent,
    required this.hasDueDate,
  });
}

/// Shared pure-Dart calculator keeping **My Books -> Active** and
/// **Active Rental Details** 100% consistent.
///
/// When [due] is `null` (book not delivered yet / server has no due date),
/// progress is strictly `0.0` (`0%`) instead of a fabricated fallback.
class RentalProgressCalculator {
  RentalProgressCalculator._();

  static RentalProgressResult compute({
    required DateTime now,
    DateTime? start,
    DateTime? due,
    String? status,
  }) {
    final cleanStatus = status?.trim() ?? '';
    if (due == null) {
      return RentalProgressResult(
        statusText: cleanStatus.isNotEmpty ? cleanStatus : 'In Progress',
        dueInText: 'Starts on delivery',
        progress: 0.0,
        urgent: false,
        hasDueDate: false,
      );
    }

    final diffDays = due.difference(now).inDays;
    if (due.isBefore(now) && diffDays < 0) {
      final lateDays = diffDays.abs().clamp(1, 999);
      return RentalProgressResult(
        statusText: 'Overdue',
        dueInText: 'Overdue by $lateDays ${lateDays == 1 ? 'day' : 'days'}',
        progress: 1.0,
        urgent: true,
        hasDueDate: true,
      );
    }

    if (diffDays == 0) {
      return const RentalProgressResult(
        statusText: 'Due Today',
        dueInText: 'Due today',
        progress: 0.95,
        urgent: true,
        hasDueDate: true,
      );
    }

    double progress = 0.0;
    if (start != null) {
      final totalHours = due.difference(start).inHours;
      if (totalHours > 0) {
        final elapsedHours = now.difference(start).inHours;
        progress = (elapsedHours / totalHours).clamp(0.0, 0.95);
      }
    }

    return RentalProgressResult(
      statusText: 'In Progress',
      dueInText: 'Due in $diffDays ${diffDays == 1 ? 'day' : 'days'}',
      progress: progress,
      urgent: diffDays == 1,
      hasDueDate: true,
    );
  }
}

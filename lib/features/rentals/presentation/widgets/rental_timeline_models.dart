class RentalTimelineItem {
  final String title;
  final String subtitle;
  final bool completed;
  final bool finalStep;

  const RentalTimelineItem({
    required this.title,
    required this.subtitle,
    required this.completed,
    this.finalStep = false,
  });
}

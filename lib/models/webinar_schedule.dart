class ScheduledWebinar {
  const ScheduledWebinar({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.scheduleLabel,
  });
  final String id, title, scheduleLabel;
  final DateTime startsAt, endsAt;
  factory ScheduledWebinar.fromJson(Map<String, dynamic> data) =>
      ScheduledWebinar(
        id: data['id'] as String,
        title: data['title'] as String,
        startsAt: DateTime.parse(data['starts_at'] as String),
        endsAt: DateTime.parse(data['ends_at'] as String),
        scheduleLabel: data['schedule_label'] as String,
      );
}

class WebinarSnapshot {
  const WebinarSnapshot({
    required this.webinarsOffered,
    required this.peopleHelped,
    this.next,
  });
  final int webinarsOffered, peopleHelped;
  final ScheduledWebinar? next;
  factory WebinarSnapshot.fromJson(Map<String, dynamic> data) =>
      WebinarSnapshot(
        webinarsOffered: (data['webinars_offered'] as num).toInt(),
        peopleHelped: (data['people_helped'] as num).toInt(),
        next: data['next'] == null
            ? null
            : ScheduledWebinar.fromJson(
                Map<String, dynamic>.from(data['next'] as Map),
              ),
      );
}

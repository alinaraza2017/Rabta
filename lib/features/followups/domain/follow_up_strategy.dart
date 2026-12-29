/// Strategy pattern: how soon a partner should be contacted again.
abstract interface class FollowUpStrategy {
  String get name;
  DateTime nextFollowUpAt(DateTime lastContactAt);
}

/// Adds calendar days (keeps the wall-clock time across DST changes).
DateTime _plusDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days, d.hour, d.minute);

/// No reply yet: a gentle nudge every 3 days.
class ColdLeadStrategy implements FollowUpStrategy {
  const ColdLeadStrategy();

  @override
  String get name => 'Cold lead: every 3 days';

  @override
  DateTime nextFollowUpAt(DateTime lastContactAt) =>
      _plusDays(lastContactAt, 3);
}

/// They replied: keep the conversation going every 2 days.
class WarmLeadStrategy implements FollowUpStrategy {
  const WarmLeadStrategy();

  @override
  String get name => 'Warm lead: every 2 days';

  @override
  DateTime nextFollowUpAt(DateTime lastContactAt) =>
      _plusDays(lastContactAt, 2);
}

/// Terms are being discussed: touch base every day.
class NegotiationStrategy implements FollowUpStrategy {
  const NegotiationStrategy();

  @override
  String get name => 'Negotiation: every day';

  @override
  DateTime nextFollowUpAt(DateTime lastContactAt) =>
      _plusDays(lastContactAt, 1);
}

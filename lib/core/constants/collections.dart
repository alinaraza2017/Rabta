/// Sub-collections of `users/{uid}`.
abstract final class Collections {
  static const partners = 'partners';
  static const interactions = 'interactions';
  static const events = 'events';
  static const documents = 'documents';
  static const mous = 'mous';
  static const tasks = 'tasks';
  static const usage = 'usage';

  static const all = [
    partners,
    interactions,
    events,
    documents,
    mous,
    tasks,
    usage,
  ];
}

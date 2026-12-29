import 'mou.dart';

/// Repository pattern: MOUs.
abstract interface class MouRepository {
  Stream<List<Mou>> watchAll();
  Future<Mou?> get(String id);
  Future<void> save(Mou mou);
  Future<void> saveAll(List<Mou> mous);
  Future<void> delete(String id);
}

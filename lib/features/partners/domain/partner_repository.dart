import 'interaction.dart';
import 'partner.dart';

/// Repository pattern: partners and their interactions.
abstract interface class PartnerRepository {
  Stream<List<Partner>> watchAll();
  Future<List<Partner>> getAll();
  Future<Partner?> get(String id);
  Future<int> count();
  Future<void> save(Partner partner);
  Future<void> saveAll(List<Partner> partners);

  /// Deletes the partner together with its interactions.
  Future<void> delete(String id);

  /// Newest first.
  Stream<List<Interaction>> watchInteractions(
    String partnerId, {
    int limit = 30,
  });
  Stream<List<Interaction>> watchRecentInteractions({int limit = 10});
  Future<List<Interaction>> history(String partnerId, {int limit = 10});

  /// Stores the interaction and the updated partner atomically.
  Future<void> logInteraction(Partner updated, Interaction interaction);
}

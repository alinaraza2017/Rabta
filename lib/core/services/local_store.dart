import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Small key-value store kept on the device (AI cache, preferences).
abstract interface class LocalStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> clear();
}

class HiveLocalStore implements LocalStore {
  HiveLocalStore(this._box, {this.maxEntries = 300});

  final Box<String> _box;
  final int maxEntries;

  @override
  String? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) async {
    await _box.put(key, value);
    // Keep the box bounded. Entries are only a cache, so any can be evicted.
    final excess = _box.length - maxEntries;
    if (excess > 0) {
      await _box.deleteAll(
        _box.keys.where((k) => k != key).take(excess).toList(),
      );
    }
  }

  @override
  Future<void> clear() => _box.clear();
}

class InMemoryLocalStore implements LocalStore {
  final Map<String, String> _data = {};

  @override
  String? read(String key) => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> clear() async => _data.clear();
}

/// Overridden in `main.dart` with Hive boxes.
final aiCacheStoreProvider = Provider<LocalStore>((_) => InMemoryLocalStore());
final settingsStoreProvider = Provider<LocalStore>((_) => InMemoryLocalStore());

import 'dart:convert';

/// 128-bit FNV-1a style hash for cache keys: equal across app restarts,
/// unlike `Object.hashCode`. Not for security purposes.
String stableHash(String text, [List<int>? extra]) {
  const prime = 0x100000001b3;
  var a = 0xcbf29ce484222325;
  var b = 0x84222325cbf29ce4;
  void add(int byte) {
    a = (a ^ byte) * prime;
    b = (b ^ (byte + 0x9e)) * prime;
  }

  utf8.encode(text).forEach(add);
  if (extra != null) {
    add(0x100);
    extra.forEach(add);
  }
  return '${a.toRadixString(16)}:${b.toRadixString(16)}';
}

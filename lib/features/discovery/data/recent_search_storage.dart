import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RecentSearchStorage {
  RecentSearchStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'discovery_recent_searches';
  static const maxItems = 10;

  final FlutterSecureStorage _storage;

  Future<List<String>> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map((item) => '$item'.trim())
          .where((item) => item.isNotEmpty)
          .take(maxItems)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<List<String>> add(String term) async {
    final normalized = term.trim();
    if (normalized.isEmpty) return read();
    final existing = await read();
    final updated = <String>[
      normalized,
      ...existing.where(
        (item) => item.toLowerCase() != normalized.toLowerCase(),
      ),
    ].take(maxItems).toList(growable: false);
    await _write(updated);
    return updated;
  }

  Future<List<String>> remove(String term) async {
    final existing = await read();
    final updated = existing
        .where((item) => item.toLowerCase() != term.trim().toLowerCase())
        .toList(growable: false);
    await _write(updated);
    return updated;
  }

  Future<void> clear() => _storage.delete(key: _key);

  Future<void> _write(List<String> items) =>
      _storage.write(key: _key, value: jsonEncode(items));
}

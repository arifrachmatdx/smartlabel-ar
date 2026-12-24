import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/scan_history_entry.dart';
import '../models/scan_result.dart';

/// Menyimpan dan memuat riwayat scan ke perangkat.
class ScanHistoryService extends ChangeNotifier {
  ScanHistoryService._();

  static final ScanHistoryService instance = ScanHistoryService._();

  static const _storageKey = 'scan_history_v1';

  List<ScanHistoryEntry> _entries = [];
  bool _loaded = false;

  List<ScanHistoryEntry> get entries => List<ScanHistoryEntry>.unmodifiable(
        _entries,
      );

  bool get isLoaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _entries = [];
    } else {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _entries = decoded
            .map(
              (item) => ScanHistoryEntry.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      } catch (_) {
        _entries = [];
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> save(ScanResult result) async {
    await loadIfNeeded();

    final entry = ScanHistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      savedAt: DateTime.now(),
      result: result,
    );

    _entries = [entry, ..._entries];
    if (_entries.length > 50) {
      _entries = _entries.take(50).toList();
    }
    await _persist();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    await loadIfNeeded();
    _entries = _entries.where((entry) => entry.id != id).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> loadIfNeeded() async {
    if (!_loaded) await load();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_entries.map((entry) => entry.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}

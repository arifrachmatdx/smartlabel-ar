import 'scan_result.dart';

/// Satu entri riwayat scan yang disimpan pengguna.
class ScanHistoryEntry {
  const ScanHistoryEntry({
    required this.id,
    required this.savedAt,
    required this.result,
  });

  final String id;
  final DateTime savedAt;
  final ScanResult result;

  String get title {
    final name = result.displayProductName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return 'Scan ${savedAt.day}/${savedAt.month}/${savedAt.year}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'savedAt': savedAt.toIso8601String(),
        'result': result.toJson(),
      };

  factory ScanHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ScanHistoryEntry(
      id: json['id'] as String,
      savedAt: DateTime.parse(json['savedAt'] as String),
      result: ScanResult.fromJson(
        Map<String, dynamic>.from(json['result'] as Map),
      ),
    );
  }
}

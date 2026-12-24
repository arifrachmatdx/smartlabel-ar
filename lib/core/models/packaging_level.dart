/// Level kemasan berdasarkan jumlah parameter label yang ditemukan.
class PackagingLevel {
  const PackagingLevel({
    required this.level,
    required this.filledStars,
    required this.title,
    required this.message,
    required this.foundCount,
    required this.totalCount,
    required this.percentage,
  });

  final int level;
  final int filledStars;
  final String title;
  final String message;
  final int foundCount;
  final int totalCount;
  final double percentage;

  /// Rating bintang 0.0–5.0 dari persentase (75% → 3.75 bintang).
  double get starRating => (percentage / 100 * 5).clamp(0.0, 5.0);

  factory PackagingLevel.fromCounts({
    required int foundCount,
    required int totalCount,
  }) {
    final safeTotal = totalCount <= 0 ? 8 : totalCount;
    final percent = (foundCount / safeTotal) * 100;

    final level = switch (foundCount) {
      >= 8 => 5,
      >= 6 => 4,
      >= 4 => 3,
      >= 2 => 2,
      >= 1 => 1,
      _ => 1,
    };

    final (title, message) = switch (level) {
      5 => (
          'Sangat Lengkap',
          'Informasi label sudah lengkap. Kemasan siap dilihat profesional.',
        ),
      4 => (
          'Hampir Lengkap',
          'Hampir sempurna! Tinggal sedikit informasi lagi.',
        ),
      3 => (
          'Cukup Baik',
          'Sebagian besar informasi sudah ada, masih bisa ditingkatkan.',
        ),
      2 => (
          'Berkembang',
          'Beberapa informasi sudah terdeteksi, masih perlu dilengkapi.',
        ),
      _ => (
          'Perlu Perbaikan',
          'Masih banyak informasi penting yang belum ada pada label.',
        ),
    };

    return PackagingLevel(
      level: level,
      filledStars: level,
      title: title,
      message: message,
      foundCount: foundCount,
      totalCount: safeTotal,
      percentage: percent,
    );
  }

  factory PackagingLevel.fromPercentage(double percentage) {
    final found = (percentage / 100 * 8).round().clamp(0, 8);
    return PackagingLevel.fromCounts(foundCount: found, totalCount: 8);
  }
}

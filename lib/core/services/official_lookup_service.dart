import 'package:url_launcher/url_launcher.dart';

/// Membuka situs resmi cek Halal / P-IRT.
class OfficialLookupService {
  OfficialLookupService._();

  static final Uri bpomUri = Uri.parse('https://sppirt.pom.go.id/cek-sppirt');
  static final Uri halalUri = Uri.parse('https://bpjph.halal.go.id/');

  static bool isHalal(String parameterName) => parameterName == 'Halal';

  static bool isBpom(String parameterName) =>
      parameterName == 'BPOM / Nomor Izin Edar';

  static bool hasOfficialCheck(String parameterName) =>
      isHalal(parameterName) || isBpom(parameterName);

  static String buttonLabel(String parameterName) {
    if (isHalal(parameterName)) return 'Cek Halal';
    if (isBpom(parameterName)) return 'Cek P-IRT';
    return 'Cek resmi';
  }

  static Uri? uriFor(String parameterName) {
    if (isHalal(parameterName)) return halalUri;
    if (isBpom(parameterName)) return bpomUri;
    return null;
  }

  /// Membuka situs resmi di browser. Return false jika gagal.
  static Future<bool> openOfficialSite(String parameterName) async {
    final uri = uriFor(parameterName);
    if (uri == null) return false;
    try {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

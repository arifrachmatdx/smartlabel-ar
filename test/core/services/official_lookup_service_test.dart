import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/services/official_lookup_service.dart';

void main() {
  group('OfficialLookupService', () {
    test('Halal dan BPOM punya tombol cek resmi', () {
      expect(OfficialLookupService.hasOfficialCheck('Halal'), isTrue);
      expect(
        OfficialLookupService.hasOfficialCheck('BPOM / Nomor Izin Edar'),
        isTrue,
      );
      expect(OfficialLookupService.hasOfficialCheck('Komposisi'), isFalse);
    });

    test('URL mengarah ke situs resmi', () {
      expect(
        OfficialLookupService.uriFor('Halal')?.host,
        'bpjph.halal.go.id',
      );
      expect(
        OfficialLookupService.uriFor('BPOM / Nomor Izin Edar')?.host,
        'sppirt.pom.go.id',
      );
    });
  });
}

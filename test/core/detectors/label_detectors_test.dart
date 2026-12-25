import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabel/core/detectors/allergen_detector.dart';
import 'package:smartlabel/core/detectors/composition_detector.dart';
import 'package:smartlabel/core/detectors/expiry_detector.dart';
import 'package:smartlabel/core/detectors/halal_detector.dart';
import 'package:smartlabel/core/detectors/nutrition_detector.dart';
import 'package:smartlabel/core/detectors/producer_detector.dart';
import 'package:smartlabel/core/models/parameter_result.dart';

void main() {
  group('HalalDetector', () {
    final detector = HalalDetector();

    test('"Halal MUI" → found', () {
      final r = detector.detect('Halal MUI');
      expect(r.status, DetectionStatus.found);
      expect(r.confidence, 0.95);
    });

    test('"HALAL INDONESIA" → found', () {
      expect(
        detector.detect('HALAL INDONESIA').status,
        DetectionStatus.found,
      );
    });

    test('logo OCR menempel atau terpisah tetap found', () {
      expect(
        detector.detect('HALALINDONESIA').status,
        DetectionStatus.found,
      );
      expect(
        detector.detect('GABUS KEJU\nHALAL\nRaffasa Bandung\nINDONESIA').status,
        DetectionStatus.found,
      );
    });

    test('"HALAL-ID.32110001375450622" → found, bukti nomor ID', () {
      final r = detector.detect('HALAL-ID.32110001375450622');
      expect(r.status, DetectionStatus.found);
      expect(r.detectedText, '32110001375450622');
    });

    test('"halal" pada kemasan → found', () {
      expect(detector.detect('Produk halal').status, DetectionStatus.found);
    });

    test('tanpa kata kunci → notDetected', () {
      expect(detector.detect('Keripik pisang').status,
          DetectionStatus.notDetected);
    });
  });

  group('CompositionDetector', () {
    final detector = CompositionDetector();

    test('"Komposisi: pisang, gula" → found', () {
      expect(
        detector.detect('Komposisi: pisang, gula, minyak').status,
        DetectionStatus.found,
      );
    });

    test('daftar bahan Cheese Stick → found', () {
      expect(
        detector
            .detect(
              'Komposisi: Terigu, Keju Edam, Tapioka, Telur, Santan, Mentega, Garam.',
            )
            .status,
        DetectionStatus.found,
      );
    });

    test('daftar bahan tanpa kata komposisi → found', () {
      expect(
        detector
            .detect(
              'Terigu, Keju Edam, Tapioka, Telur, Santan, Mentega, Garam.',
            )
            .status,
        DetectionStatus.found,
      );
    });

    test('"komposisi" saja → needsVerification', () {
      expect(
        detector.detect('lihat komposisi').status,
        DetectionStatus.needsVerification,
      );
    });

    test('OCR "Kompossi" dan ejaan bahan rusak → found', () {
      expect(
        detector
            .detect(
              'Kompossi: Teriau, Kelu Edan, Margarin, Telur, Santn, Garam',
            )
            .status,
        DetectionStatus.found,
      );
    });

    test('OCR "Kompi" dengan daftar terpisah titik → found', () {
      expect(
        detector
            .detect('Kompi:\nTeriau. Kelu Ede\nMargarin, Telur, Santn')
            .status,
        DetectionStatus.found,
      );
    });

    test('kalimat pemasaran keju edam tidak jadi komposisi', () {
      expect(
        detector
            .detect(
              'cemilan gurih yang di buat dari keju edam pilihan berkualitas',
            )
            .status,
        DetectionStatus.notDetected,
      );
    });
  });

  group('ProducerDetector', () {
    final detector = ProducerDetector();

    test('"Diproduksi oleh UMKM Maju Jaya" → found, evidence frasa saja', () {
      final result = detector.detect('Diproduksi oleh UMKM Maju Jaya');
      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, 'diproduksi oleh');
    });

    test('"Diproduksi Oleh :" tanpa nama → found', () {
      final result = detector.detect('Diproduksi Oleh :');
      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, 'diproduksi oleh');
    });

    test('"diproduksi :" → found', () {
      final result = detector.detect('diproduksi : ASANDI COOKIES');
      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, 'diproduksi');
    });

    test('"DiproduksiOleh" tanpa spasi → found', () {
      expect(
        detector.detect('DiproduksiOleh : ASANDI COOKIES').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Dlproduksi Oleh" → found', () {
      expect(
        detector.detect('Dlproduksi Oleh : ASANDI COOKIES').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Diproduksi OIeh" → found', () {
      expect(
        detector.detect('Diproduksi OIeh : ASANDI COOKIES').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Diproduksi" saja → found', () {
      expect(
        detector.detect('Diproduksi ASANDI COOKIES Bandung').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Dibuat di Indonesia" → found', () {
      expect(
        detector.detect('Dibuat di Indonesia').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Dikemas Oleh" → found', () {
      expect(
        detector.detect('Dikemas Oleh : ASANDI COOKIES').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Didistribusikan Oleh" → found', () {
      expect(
        detector.detect('Didistribusikan Oleh : PT MAJU').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Diproduksi.Oleh" dan "Diproduksi-Oleh" → found', () {
      expect(
        detector.detect('Diproduksi.Oleh : ASANDI COOKIES').status,
        DetectionStatus.found,
      );
      expect(
        detector.detect('Diproduksi-Oleh : ASANDI COOKIES').status,
        DetectionStatus.found,
      );
    });

    test('OCR label Cheese Stick produsen → found', () {
      expect(
        detector
            .detect(
              'HALAL INDONESIA SNI Diproduksi Oleh : ASANDI COOKIES Bandung 40191 - Indonesia',
            )
            .status,
        DetectionStatus.found,
      );
    });

    test('nama usaha saja tidak jadi Produsen', () {
      expect(
        detector.detect('ASANDI COOKIES Bandung 40191 - Indonesia').status,
        DetectionStatus.notDetected,
      );
    });

    test('teks komposisi saja tidak jadi Produsen', () {
      expect(
        detector
            .detect(
              'Komposisi: Terigu, Keju Edam, Tapioka, Telur, Santan, Mentega, Garam.',
            )
            .status,
        DetectionStatus.notDetected,
      );
    });
  });

  group('ExpiryDetector', () {
    final detector = ExpiryDetector();

    test('"Kedaluwarsa: 12/2027" → found', () {
      expect(
        detector.detect('Kedaluwarsa: 12/2027').status,
        DetectionStatus.found,
      );
    });

    test('"Baik digunakan sebelum :" tanpa tanggal → found', () {
      expect(
        detector.detect('Baik digunakan sebelum :').status,
        DetectionStatus.found,
      );
    });

    test('teks label Cheese Stick kedaluwarsa → found', () {
      expect(
        detector
            .detect(
              'Kode Produksi :\nBaik digunakan sebelum :\n1 2 3 2026 2027 2028',
            )
            .status,
        DetectionStatus.found,
      );
    });

    test('OCR "baik di gunakan sebelum" → found', () {
      expect(
        detector.detect('baik di gunakan sebelum').status,
        DetectionStatus.found,
      );
    });

    test('"exp" saja → needsVerification', () {
      expect(detector.detect('lihat exp').status,
          DetectionStatus.needsVerification);
    });

    test('"sebelum: 2026" menyimpan tahun sebagai bukti', () {
      final result = detector.detect('sebelum: 1 2 3 2026 2027');
      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('2026'));
    });

    test('OCR "baik digunakan sebefum" → found', () {
      expect(
        detector.detect('baik digunakan sebefum').status,
        DetectionStatus.found,
      );
    });

    test('"berlaku sampai 12/2027" → found', () {
      expect(
        detector.detect('Berlaku sampai 12/2027').status,
        DetectionStatus.found,
      );
    });

    test('"digunakan sebelum" → found', () {
      expect(
        detector.detect('digunakan sebelum').status,
        DetectionStatus.found,
      );
    });

    test('OCR "kedaluarsa 08/2027" → found', () {
      expect(
        detector.detect('kedaluarsa 08/2027').status,
        DetectionStatus.found,
      );
    });

    test('"BDS: 12/2026" → found', () {
      expect(detector.detect('BDS: 12/2026').status, DetectionStatus.found);
    });

    test('hanya bulan/tahun "12/2027" → found', () {
      expect(detector.detect('12/2027').status, DetectionStatus.found);
    });

    test('hanya deret tahun tanpa frasa → found', () {
      expect(
        detector.detect('2025 2026 2027 2028 2029').status,
        DetectionStatus.found,
      );
    });

    test('grid stempel Cheese Stick → found', () {
      expect(
        detector
            .detect(
              'Kode Produksi : 1 2 3 4 5 6 7 8 9 10 11 12 2025 2026 2027 2028 2029',
            )
            .status,
        DetectionStatus.found,
      );
    });

    test('baik digunakan dan tahun terpisah dalam teks gabungan → found', () {
      expect(
        detector
            .detect(
              'halal id komposisi baik digunakan sebelum p-irt 2053273080314 2026 2027',
            )
            .status,
        DetectionStatus.found,
      );
    });

    test('OCR "baik di guna kan sebelum" + tahun → found', () {
      expect(
        detector.detect('baik di guna kan sebelum 2026 2027').status,
        DetectionStatus.found,
      );
    });
  });

  group('NutritionDetector', () {
    final detector = NutritionDetector();

    test('"Energi 520 kkal" → found', () {
      expect(
        detector.detect('Informasi Nilai Gizi: Energi 520 kkal').status,
        DetectionStatus.found,
      );
    });
  });

  group('AllergenDetector', () {
    final detector = AllergenDetector();

    test('"Alergen: mengandung kacang" → found', () {
      expect(
        detector.detect('Alergen: mengandung kacang').status,
        DetectionStatus.found,
      );
    });

    test('"Produk ini mengandung telur" → found', () {
      expect(
        detector.detect('Peringatan: Produk ini mengandung telur').status,
        DetectionStatus.found,
      );
    });

    test('daftar komposisi dengan telur bukan alergen', () {
      expect(
        detector
            .detect('Komposisi: Terigu, Keju, Tapioka, Telur, Santan, Garam')
            .status,
        DetectionStatus.notDetected,
      );
    });

    test('"telur" saja di teks komposisi → notDetected', () {
      expect(
        detector.detect('terigu, ej margarin, el ara telur').status,
        DetectionStatus.notDetected,
      );
    });

    test('"alergen" saja → needsVerification', () {
      expect(
        detector.detect('informasi alergen').status,
        DetectionStatus.needsVerification,
      );
    });
  });
}

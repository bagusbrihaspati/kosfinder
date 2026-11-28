import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/utils/validators.dart';

void main() {
  group('T17: KosFormValidator Unit Tests', () {
    group('validateName', () {
      test('mengembalikan error saat nama kosong atau whitespace', () {
        expect(KosFormValidator.validateName(null), equals('Nama kos wajib diisi'));
        expect(KosFormValidator.validateName(''), equals('Nama kos wajib diisi'));
        expect(KosFormValidator.validateName('   '), equals('Nama kos wajib diisi'));
      });

      test('mengembalikan error saat panjang nama melebihi 100 karakter', () {
        final longName = 'A' * 101;
        expect(
          KosFormValidator.validateName(longName),
          equals('Nama kos maksimal 100 karakter'),
        );
      });

      test('mengembalikan null untuk nama yang valid', () {
        expect(KosFormValidator.validateName('Kos Melati Putri'), isNull);
        expect(KosFormValidator.validateName('A' * 100), isNull);
      });
    });

    group('validateType', () {
      test('mengembalikan error saat tipe kosong', () {
        expect(KosFormValidator.validateType(null), equals('Tipe kos wajib dipilih'));
        expect(KosFormValidator.validateType(''), equals('Tipe kos wajib dipilih'));
      });

      test('mengembalikan error saat tipe bukan putra, putri, atau campur', () {
        expect(
          KosFormValidator.validateType('umum'),
          equals('Tipe kos harus salah satu dari: putra, putri, atau campur'),
        );
      });

      test('mengembalikan null untuk tipe valid', () {
        expect(KosFormValidator.validateType('putra'), isNull);
        expect(KosFormValidator.validateType('Putri'), isNull);
        expect(KosFormValidator.validateType('CAMPUR'), isNull);
      });
    });

    group('validatePrice', () {
      test('mengembalikan error saat harga sewa kosong', () {
        expect(KosFormValidator.validatePrice(null), equals('Harga sewa wajib diisi'));
        expect(KosFormValidator.validatePrice(''), equals('Harga sewa wajib diisi'));
      });

      test('mengembalikan error saat format bukan angka', () {
        expect(
          KosFormValidator.validatePrice('bukan_angka'),
          equals('Harga sewa harus berupa angka valid'),
        );
      });

      test('mengembalikan error saat harga kurang dari 100.000', () {
        expect(
          KosFormValidator.validatePrice('99999'),
          equals('Harga sewa harus antara Rp100.000 s.d. Rp50.000.000'),
        );
      });

      test('mengembalikan error saat harga lebih dari 50.000.000', () {
        expect(
          KosFormValidator.validatePrice('50000001'),
          equals('Harga sewa harus antara Rp100.000 s.d. Rp50.000.000'),
        );
      });

      test('mengembalikan null untuk harga yang valid dan menangani separator titik', () {
        expect(KosFormValidator.validatePrice('100000'), isNull);
        expect(KosFormValidator.validatePrice('1.500.000'), isNull);
        expect(KosFormValidator.validatePrice('50000000'), isNull);
      });
    });

    group('validateAvailableRooms', () {
      test('mengembalikan error saat kamar kosong', () {
        expect(
          KosFormValidator.validateAvailableRooms(null),
          equals('Jumlah kamar wajib diisi'),
        );
        expect(
          KosFormValidator.validateAvailableRooms(''),
          equals('Jumlah kamar wajib diisi'),
        );
      });

      test('mengembalikan error saat format bukan integer', () {
        expect(
          KosFormValidator.validateAvailableRooms('dua'),
          equals('Jumlah kamar harus berupa angka bulat'),
        );
      });

      test('mengembalikan error saat jumlah kamar bernilai negatif', () {
        expect(
          KosFormValidator.validateAvailableRooms('-1'),
          equals('Jumlah kamar tidak boleh negatif'),
        );
      });

      test('mengembalikan null untuk jumlah kamar valid (termasuk 0 untuk kos penuh)', () {
        expect(KosFormValidator.validateAvailableRooms('0'), isNull);
        expect(KosFormValidator.validateAvailableRooms('5'), isNull);
      });
    });

    group('validateArea & validateAddress', () {
      test('mengembalikan error saat area atau alamat kosong', () {
        expect(KosFormValidator.validateArea(null), equals('Area kos wajib diisi'));
        expect(KosFormValidator.validateArea(''), equals('Area kos wajib diisi'));
        expect(KosFormValidator.validateAddress(null), equals('Alamat kos wajib diisi'));
        expect(KosFormValidator.validateAddress(''), equals('Alamat kos wajib diisi'));
      });

      test('mengembalikan error saat panjang melebihi 200 karakter', () {
        expect(
          KosFormValidator.validateArea('A' * 201),
          equals('Area kos maksimal 200 karakter'),
        );
        expect(
          KosFormValidator.validateAddress('B' * 201),
          equals('Alamat kos maksimal 200 karakter'),
        );
      });

      test('mengembalikan null untuk area dan alamat valid', () {
        expect(KosFormValidator.validateArea('Pogung Baru'), isNull);
        expect(KosFormValidator.validateAddress('Jl. Kaliurang KM 5 No. 12'), isNull);
      });
    });

    group('validateDescription', () {
      test('mengembalikan null jika deskripsi kosong (opsional)', () {
        expect(KosFormValidator.validateDescription(null), isNull);
        expect(KosFormValidator.validateDescription(''), isNull);
        expect(KosFormValidator.validateDescription('   '), isNull);
      });

      test('mengembalikan error jika deskripsi melebihi 500 karakter', () {
        expect(
          KosFormValidator.validateDescription('D' * 501),
          equals('Deskripsi kos maksimal 500 karakter'),
        );
      });

      test('mengembalikan null jika deskripsi valid', () {
        expect(
          KosFormValidator.validateDescription('Kos nyaman dekat kampus UGM.'),
          isNull,
        );
      });
    });

    group('validateContact', () {
      test('mengembalikan error jika nomor kontak kosong', () {
        expect(
          KosFormValidator.validateContact(null),
          equals('Nomor kontak wajib diisi'),
        );
        expect(
          KosFormValidator.validateContact(''),
          equals('Nomor kontak wajib diisi'),
        );
      });

      test('mengembalikan error jika nomor kontak mengandung karakter non-angka', () {
        expect(
          KosFormValidator.validateContact('0812345abcde'),
          equals('Nomor kontak hanya boleh berisi angka'),
        );
      });

      test('mengembalikan error jika tidak diawali 08 atau +62', () {
        expect(
          KosFormValidator.validateContact('02176543210'),
          equals('Nomor kontak harus diawali 08 atau +62'),
        );
      });

      test('mengembalikan error jika panjang digit kurang dari 10 atau lebih dari 15', () {
        expect(
          KosFormValidator.validateContact('08123'),
          equals('Nomor kontak harus terdiri dari 10-15 digit'),
        );
        expect(
          KosFormValidator.validateContact('0812345678901234'),
          equals('Nomor kontak harus terdiri dari 10-15 digit'),
        );
      });

      test('mengembalikan null untuk nomor kontak format 08 dan +62 valid', () {
        expect(KosFormValidator.validateContact('08123456789'), isNull);
        expect(KosFormValidator.validateContact('0812345678'), isNull);
        expect(KosFormValidator.validateContact('+628123456789'), isNull);
        expect(KosFormValidator.validateContact('+628123456789012'), isNull);
      });
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/domain/entities/filter_criteria.dart';
import 'package:kosfinder/presentation/providers/kos_list_provider.dart';

class MockKosRepository extends KosRepository {
  final Future<List<Kos>> Function()? onGetAllKos;
  MockKosRepository({this.onGetAllKos});

  @override
  Future<List<Kos>> getAllKos() async {
    if (onGetAllKos != null) return onGetAllKos!();
    return [];
  }
}

void main() {
  final kosPutriLengkap = Kos(
    id: 'k01',
    ownerId: 'owner01',
    name: 'Kos Putri Melati',
    type: 'putri',
    pricePerMonth: 1500000,
    availableRooms: 3,
    area: 'Pogung Baru',
    address: 'Jl. Pogung Baru No. 12',
    contactNumber: '081234567890',
    facilityWifi: true,
    facilityAc: true,
    facilityInsideBathroom: true,
    facilityBed: true,
    facilityMotorcycleParking: true,
  );

  final kosPutriSederhana = Kos(
    id: 'k02',
    ownerId: 'owner01',
    name: 'Kos Putri Mawar',
    type: 'putri',
    pricePerMonth: 800000,
    availableRooms: 1,
    area: 'Pogung Kidul',
    address: 'Jl. Kaliurang KM 5',
    contactNumber: '081234567891',
    facilityWifi: true,
    facilityAc: false,
    facilityInsideBathroom: false,
    facilityBed: true,
    facilityMotorcycleParking: true,
  );

  final kosPutraEkonomis = Kos(
    id: 'k03',
    ownerId: 'owner02',
    name: 'Kos Putra Barokah',
    type: 'putra',
    pricePerMonth: 1000000,
    availableRooms: 2,
    area: 'Pogung Lor',
    address: 'Jl. Pogung Lor No. 5',
    contactNumber: '081234567892',
    facilityWifi: true,
    facilityAc: false,
    facilityInsideBathroom: true,
    facilityBed: true,
    facilityMotorcycleParking: true,
  );

  final kosCampurMewah = Kos(
    id: 'k04',
    ownerId: 'owner03',
    name: 'Kos Campur Eksklusif',
    type: 'campur',
    pricePerMonth: 3000000,
    availableRooms: 0,
    area: 'Gejayan',
    address: 'Jl. Affandi No. 8',
    contactNumber: '081234567893',
    facilityWifi: true,
    facilityAc: true,
    facilityInsideBathroom: true,
    facilityBed: true,
    facilityMotorcycleParking: true,
  );

  final allTestKos = [
    kosPutriLengkap,
    kosPutriSederhana,
    kosPutraEkonomis,
    kosCampurMewah,
  ];

  group('T09: FilterCriteria Entity Tests', () {
    test('Kondisi awal FilterCriteria tidak ada filter yang aktif', () {
      const criteria = FilterCriteria();

      expect(criteria.type, isNull);
      expect(criteria.minPrice, isNull);
      expect(criteria.maxPrice, isNull);
      expect(criteria.facilityWifi, isFalse);
      expect(criteria.facilityAc, isFalse);
      expect(criteria.facilityInsideBathroom, isFalse);
      expect(criteria.facilityBed, isFalse);
      expect(criteria.facilityMotorcycleParking, isFalse);
      expect(criteria.isTypeActive, isFalse);
      expect(criteria.isMinPriceActive, isFalse);
      expect(criteria.isMaxPriceActive, isFalse);
      expect(criteria.activeFiltersCount, equals(0));
      expect(criteria.isActive, isFalse);
    });

    test('Penghitungan jumlah filter aktif (activeFiltersCount)', () {
      // Tipe 'semua' tidak dihitung sebagai filter aktif
      const criteriaSemua = FilterCriteria(type: 'semua');
      expect(criteriaSemua.isTypeActive, isFalse);
      expect(criteriaSemua.activeFiltersCount, equals(0));

      // Tipe 'putri' dihitung sebagai 1 filter aktif
      const criteriaTipe = FilterCriteria(type: 'putri');
      expect(criteriaTipe.isTypeActive, isTrue);
      expect(criteriaTipe.activeFiltersCount, equals(1));

      // Rentang harga minimum & maksimum
      const criteriaHarga = FilterCriteria(
        minPrice: 500000,
        maxPrice: 2000000,
      );
      expect(criteriaHarga.isMinPriceActive, isTrue);
      expect(criteriaHarga.isMaxPriceActive, isTrue);
      expect(criteriaHarga.activeFiltersCount, equals(2));

      // Kombinasi tipe + harga + 5 fasilitas
      const criteriaLengkap = FilterCriteria(
        type: 'putri',
        minPrice: 500000,
        maxPrice: 2000000,
        facilityWifi: true,
        facilityAc: true,
        facilityInsideBathroom: true,
        facilityBed: true,
        facilityMotorcycleParking: true,
      );
      expect(criteriaLengkap.activeFiltersCount, equals(8));
      expect(criteriaLengkap.isActive, isTrue);
    });

    test('Penyaringan tipe kos (case-insensitive & logika pencocokan)', () {
      const filterPutri = FilterCriteria(type: 'putri');
      expect(filterPutri.matches(kosPutriLengkap), isTrue);
      expect(filterPutri.matches(kosPutraEkonomis), isFalse);
      expect(filterPutri.matches(kosCampurMewah), isFalse);

      const filterPutra = FilterCriteria(type: 'PUTRA');
      expect(filterPutra.matches(kosPutraEkonomis), isTrue);
      expect(filterPutra.matches(kosPutriLengkap), isFalse);

      const filterCampur = FilterCriteria(type: 'Campur');
      expect(filterCampur.matches(kosCampurMewah), isTrue);
      expect(filterCampur.matches(kosPutriLengkap), isFalse);
    });

    test('Penyaringan rentang harga minimum dan maksimum', () {
      // Filter harga maksimum <= 1.500.000
      const filterMax = FilterCriteria(maxPrice: 1500000);
      expect(filterMax.matches(kosPutriLengkap), isTrue); // 1.500.000
      expect(filterMax.matches(kosPutriSederhana), isTrue); // 800.000
      expect(filterMax.matches(kosPutraEkonomis), isTrue); // 1.000.000
      expect(filterMax.matches(kosCampurMewah), isFalse); // 3.000.000

      // Filter harga minimum >= 1.000.000
      const filterMin = FilterCriteria(minPrice: 1000000);
      expect(filterMin.matches(kosPutriSederhana), isFalse); // 800.000
      expect(filterMin.matches(kosPutraEkonomis), isTrue); // 1.000.000
      expect(filterMin.matches(kosCampurMewah), isTrue); // 3.000.000

      // Filter rentang 900.000 s.d. 1.800.000
      const filterRentang = FilterCriteria(minPrice: 900000, maxPrice: 1800000);
      expect(filterRentang.matches(kosPutriSederhana), isFalse);
      expect(filterRentang.matches(kosPutriLengkap), isTrue);
      expect(filterRentang.matches(kosPutraEkonomis), isTrue);
      expect(filterRentang.matches(kosCampurMewah), isFalse);
    });

    test('Penyaringan fasilitas dengan logika AND (harus memenuhi semua yang dipilih)', () {
      // Filter hanya AC
      const filterAc = FilterCriteria(facilityAc: true);
      expect(filterAc.matches(kosPutriLengkap), isTrue);
      expect(filterAc.matches(kosCampurMewah), isTrue);
      expect(filterAc.matches(kosPutriSederhana), isFalse);
      expect(filterAc.matches(kosPutraEkonomis), isFalse);

      // Filter AC DAN Kamar Mandi Dalam (keduanya harus true)
      const filterAcKamarMandi = FilterCriteria(
        facilityAc: true,
        facilityInsideBathroom: true,
      );
      expect(filterAcKamarMandi.matches(kosPutriLengkap), isTrue);
      expect(filterAcKamarMandi.matches(kosCampurMewah), isTrue);
      expect(filterAcKamarMandi.matches(kosPutriSederhana), isFalse);
      expect(filterAcKamarMandi.matches(kosPutraEkonomis), isFalse);
    });

    test('US03-AC1: Kombinasi tipe Putri, harga maks 1.500.000, WiFi dan AC', () {
      const criteria = FilterCriteria(
        type: 'putri',
        maxPrice: 1500000,
        facilityWifi: true,
        facilityAc: true,
      );

      // kosPutriLengkap: putri, 1.5jt, wifi=true, ac=true -> COCOK
      expect(criteria.matches(kosPutriLengkap), isTrue);

      // kosPutriSederhana: putri, 800rb, wifi=true, ac=false -> GAGAL karena tidak ada AC
      expect(criteria.matches(kosPutriSederhana), isFalse);

      // kosPutraEkonomis: putra -> GAGAL karena bukan putri
      expect(criteria.matches(kosPutraEkonomis), isFalse);

      // kosCampurMewah: harga 3jt, tipe campur -> GAGAL
      expect(criteria.matches(kosCampurMewah), isFalse);
    });

    test('copyWith dan kesetaraan (equality)', () {
      const initial = FilterCriteria(type: 'putra', maxPrice: 1000000);
      final modified = initial.copyWith(facilityWifi: true);

      expect(modified.type, equals('putra'));
      expect(modified.maxPrice, equals(1000000));
      expect(modified.facilityWifi, isTrue);

      final cleared = modified.copyWith(clearType: true, clearMaxPrice: true);
      expect(cleared.type, isNull);
      expect(cleared.maxPrice, isNull);
      expect(cleared.facilityWifi, isTrue);

      expect(
        const FilterCriteria(type: 'putri'),
        equals(const FilterCriteria(type: 'PUTRI')),
      );
    });
  });

  group('T09: KosListProvider Filter Integration Tests', () {
    test('State awal provider memiliki filter kosong dan activeFiltersCount == 0', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => allTestKos);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      expect(provider.activeFiltersCount, equals(0));
      expect(provider.isFilterActive, isFalse);
      expect(provider.isFilterEmpty, isFalse);
      expect(provider.kosList.length, equals(4));
    });

    test('Menerapkan filter memperbarui kosList dan activeFiltersCount', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => allTestKos);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      provider.setFilterCriteria(
        const FilterCriteria(
          type: 'putri',
          maxPrice: 1500000,
          facilityWifi: true,
          facilityAc: true,
        ),
      );

      expect(provider.activeFiltersCount, equals(4));
      expect(provider.isFilterActive, isTrue);
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Kos Putri Melati'));
      expect(provider.allKos.length, equals(4));
    });

    test('US03-AC2: Filter yang tidak cocok menghasilkan empty state isFilterEmpty == true', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => allTestKos);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      // Cari kos putra dengan AC dan harga maks 500.000 (tidak ada yang cocok)
      provider.setFilterCriteria(
        const FilterCriteria(
          type: 'putra',
          maxPrice: 500000,
          facilityAc: true,
        ),
      );

      expect(provider.isFilterActive, isTrue);
      expect(provider.kosList, isEmpty);
      expect(provider.isFilterEmpty, isTrue);
      expect(provider.allKos.length, equals(4));
    });

    test('resetFilter mereset seluruh kriteria dan mengembalikan seluruh kos', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => allTestKos);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      provider.setFilterCriteria(const FilterCriteria(type: 'campur'));
      expect(provider.kosList.length, equals(1));

      provider.resetFilter();
      expect(provider.activeFiltersCount, equals(0));
      expect(provider.isFilterActive, isFalse);
      expect(provider.isFilterEmpty, isFalse);
      expect(provider.kosList.length, equals(4));
    });

    test('Pencarian kata kunci dan filter kriteria bekerja bersamaan secara konsisten', () async {
      final mockRepo = MockKosRepository(onGetAllKos: () async => allTestKos);
      final provider = KosListProvider(repository: mockRepo);
      await provider.fetchAllKos();

      // Filter hanya tipe putri (ada 2: Melati & Mawar)
      provider.setFilterCriteria(const FilterCriteria(type: 'putri'));
      expect(provider.kosList.length, equals(2));

      // Ditambah pencarian 'melati'
      provider.setSearchQuery('melati');
      expect(provider.kosList.length, equals(1));
      expect(provider.kosList.first.name, equals('Kos Putri Melati'));

      // Hapus pencarian, kembali 2 kos putri
      provider.clearSearch();
      expect(provider.kosList.length, equals(2));
    });
  });
}

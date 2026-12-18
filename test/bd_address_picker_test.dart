import 'package:bd_address_picker/bd_address_picker.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BdAddressService dataset & queries', () {
    test('has all 8 divisions', () {
      final divisions = BdAddressService.getDivisions();
      final districts = divisions
          .expand(
            (division) => BdAddressService.getDistrictsByDivision(division.id),
          )
          .toList();
      final upazilaCount = districts.fold<int>(
        0,
        (count, district) =>
            count + BdAddressService.getUpazilasByDistrict(district.id).length,
      );
      expect(divisions.length, 8);
      expect(divisions.any((d) => d.nameEn == 'Dhaka'), isTrue);
      expect(divisions.any((d) => d.nameBn == 'ঢাকা'), isTrue);
      expect(districts.length, 64);
      expect(upazilaCount, 539);
      expect(BdAddressService.getPostalCodes().length, 1342);
    });

    test('cascading districts and upazilas return expected counts', () {
      final dhakaDiv = BdAddressService.getDivisions()
          .firstWhere((d) => d.nameEn == 'Dhaka');
      final districts = BdAddressService.getDistrictsByDivision(dhakaDiv.id);
      expect(districts.isNotEmpty, isTrue);
      expect(districts.any((d) => d.nameEn == 'Dhaka'), isTrue);

      final dhakaDist = districts.firstWhere((d) => d.nameEn == 'Dhaka');
      final upazilas = BdAddressService.getUpazilasByDistrict(dhakaDist.id);
      expect(upazilas.any((u) => u.nameEn == 'Savar'), isTrue);
      expect(upazilas.any((u) => u.nameEn == 'Dhanmondi'), isTrue);
      expect(upazilas.any((u) => u.nameEn == 'Uttara'), isTrue);
    });

    test('reverse lookup by postal code supports English and Bangla digits', () {
      final enHits = BdAddressService.findByPostalCode('1209');
      expect(enHits.isNotEmpty, isTrue);
      expect(enHits.first.division.nameEn, 'Dhaka');
      expect(enHits.first.postalCode?.code, '1209');

      final bnHits = BdAddressService.findByPostalCode('১২০৯');
      expect(bnHits.isNotEmpty, isTrue);
      expect(bnHits.first.postalCode?.code, '1209');

      final uttaraHits = BdAddressService.findByPostalCode('1230');
      expect(uttaraHits.isNotEmpty, isTrue);
      expect(uttaraHits.first.division.nameEn, 'Dhaka');
      expect(uttaraHits.first.postalCode?.subOfficeBn, isNotEmpty);
    });

    test('search supports old/new spelling aliases and Bangla text', () {
      final chittagong = BdAddressService.search('Chittagong');
      expect(
        chittagong.any((r) => r.division.nameEn == 'Chattogram'),
        isTrue,
      );

      final comilla = BdAddressService.search('Comilla');
      expect(
        comilla.any((r) => r.district?.nameEn == 'Cumilla'),
        isTrue,
      );

      final savarBn = BdAddressService.search('সাভার');
      expect(
        savarBn.any((r) => r.upazila?.nameEn == 'Savar'),
        isTrue,
      );
      expect(BdAddressService.search('Savar', limit: 0), isEmpty);
      expect(BdAddressService.matchesQuery('1209', '', '১২০'), isTrue);
    });
  });

  group('BdAddress model & controller', () {
    test('formats address and round-trips JSON', () {
      final hit = BdAddressService.findByPostalCode('1209').first;
      final address = hit.toAddress(streetAddress: 'House 12, Road 4');

      expect(address.formattedAddress(language: BdLanguage.english),
          contains('House 12, Road 4'));
      expect(address.formattedAddress(language: BdLanguage.english),
          contains('1209'));
      expect(address.formattedAddress(language: BdLanguage.bangla),
          contains('১২০৯'));

      final restored = BdAddress.fromJson(address.toJson());
      expect(restored, address);
      expect(hit.displayPath(BdLanguage.bangla), contains('১২০৯'));
    });

    test('controller resets dependent fields when parent changes', () {
      final controller = BdAddressController();
      final divisions = BdAddressService.getDivisions();
      final dhakaDiv = divisions.firstWhere((d) => d.nameEn == 'Dhaka');
      final chattogramDiv =
          divisions.firstWhere((d) => d.nameEn == 'Chattogram');

      final dhakaDist =
          BdAddressService.getDistrictsByDivision(dhakaDiv.id).first;
      controller.selectDivision(dhakaDiv);
      controller.selectDistrict(dhakaDist);
      expect(controller.value.district, dhakaDist);

      controller.selectDivision(chattogramDiv);
      expect(controller.value.division, chattogramDiv);
      expect(controller.value.district, isNull);
      expect(controller.value.upazila, isNull);
      expect(controller.value.postalCode, isNull);

      controller.setStreetAddress('Road 4');
      controller.setStreetAddress(null);
      expect(controller.value.streetAddress, isNull);

      controller.dispose();
    });
  });

  group('BdAddressPicker widget', () {
    testWidgets('renders bilingual labels and selects division via sheet',
        (tester) async {
      BdAddress? latest;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: BdAddressPicker(
                language: BdLanguage.english,
                onChanged: (addr) => latest = addr,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Division'), findsOneWidget);
      expect(find.text('District'), findsOneWidget);
      expect(find.text('Upazila / Thana'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.map_outlined));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, 'Dhaka');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dhaka').last);
      await tester.pumpAndSettle();

      expect(latest?.division?.nameEn, 'Dhaka');
    });

    testWidgets('BdAddressFormField shows validation error when incomplete',
        (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: BdAddressFormField(
                validator: (addr) => (addr == null || !addr.isComplete)
                    ? 'Address incomplete'
                    : null,
              ),
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Address incomplete'), findsOneWidget);
    });
  });
}

import 'package:flutter/foundation.dart';

import '../models/bd_address.dart';
import '../models/bd_district.dart';
import '../models/bd_division.dart';
import '../models/bd_postal_code.dart';
import '../models/bd_upazila.dart';
import '../services/bd_address_service.dart';

/// A controller for reading and programmatically updating a [BdAddress].
class BdAddressController extends ValueNotifier<BdAddress> {
  /// Creates a [BdAddressController] with an optional [initialAddress].
  BdAddressController([BdAddress? initialAddress])
      : super(initialAddress ?? const BdAddress());

  /// Selects a [division] and resets dependent district, upazila, and postcode.
  void selectDivision(BdDivision? division) {
    if (division == value.division) return;
    value = BdAddress(
      division: division,
      streetAddress: value.streetAddress,
    );
  }

  /// Selects a [district] and resets dependent upazila and postcode.
  void selectDistrict(BdDistrict? district) {
    if (district == value.district) return;
    final division = district != null
        ? (BdAddressService.getDivisionById(district.divisionId) ??
            value.division)
        : value.division;
    value = BdAddress(
      division: division,
      district: district,
      streetAddress: value.streetAddress,
    );
  }

  /// Selects an [upazila] and resets or auto-fills the postal code.
  void selectUpazila(BdUpazila? upazila) {
    if (upazila == value.upazila) return;
    final district = upazila != null
        ? (BdAddressService.getDistrictById(upazila.districtId) ??
            value.district)
        : value.district;
    final division = district != null
        ? (BdAddressService.getDivisionById(district.divisionId) ??
            value.division)
        : value.division;

    BdPostalCode? autoPostalCode;
    if (upazila != null) {
      final codes = BdAddressService.getPostalCodes(
        district: district,
        upazila: upazila,
      );
      if (codes.length == 1) {
        autoPostalCode = codes.first;
      }
    }

    value = BdAddress(
      division: division,
      district: district,
      upazila: upazila,
      postalCode: autoPostalCode,
      streetAddress: value.streetAddress,
    );
  }

  /// Selects a [postalCode].
  void selectPostalCode(BdPostalCode? postalCode) {
    if (postalCode == value.postalCode) return;
    value = value.copyWith(
      postalCode: postalCode,
      clearPostalCode: postalCode == null,
    );
  }

  /// Updates the optional street/house address line.
  void setStreetAddress(String? street) {
    if (street == value.streetAddress) return;
    value = value.copyWith(
      streetAddress: street,
      clearStreetAddress: street == null,
    );
  }

  /// Applies a [BdAddressSearchResult] (from quick search or postal lookup).
  void applySearchResult(BdAddressSearchResult result) {
    value = result.toAddress(streetAddress: value.streetAddress);
  }

  /// Replaces the entire [BdAddress].
  void setAddress(BdAddress address) {
    value = address;
  }

  /// Clears all selected fields.
  void clear() {
    value = const BdAddress();
  }
}

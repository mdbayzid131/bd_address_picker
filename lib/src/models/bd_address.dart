import 'bd_district.dart';
import 'bd_division.dart';
import 'bd_language.dart';
import 'bd_postal_code.dart';
import 'bd_upazila.dart';

/// Represents a complete or partial Bangladesh address selection.
class BdAddress {
  /// Creates a [BdAddress] instance.
  const BdAddress({
    this.division,
    this.district,
    this.upazila,
    this.postalCode,
    this.streetAddress,
  });

  /// Creates a [BdAddress] from a JSON map.
  factory BdAddress.fromJson(Map<String, dynamic> json) {
    return BdAddress(
      division: json['division'] != null
          ? BdDivision.fromJson(json['division'] as Map<String, dynamic>)
          : null,
      district: json['district'] != null
          ? BdDistrict.fromJson(json['district'] as Map<String, dynamic>)
          : null,
      upazila: json['upazila'] != null
          ? BdUpazila.fromJson(json['upazila'] as Map<String, dynamic>)
          : null,
      postalCode: json['postalCode'] != null
          ? BdPostalCode.fromJson(json['postalCode'] as Map<String, dynamic>)
          : null,
      streetAddress: json['streetAddress'] as String?,
    );
  }

  /// Selected administrative division.
  final BdDivision? division;

  /// Selected administrative district.
  final BdDistrict? district;

  /// Selected upazila or thana.
  final BdUpazila? upazila;

  /// Selected or auto-matched postal code.
  final BdPostalCode? postalCode;

  /// Optional house, road, or street line entered by the user.
  final String? streetAddress;

  /// Whether division, district, and upazila are all selected.
  bool get isComplete => division != null && district != null && upazila != null;

  /// Whether nothing has been selected or entered yet.
  bool get isEmpty =>
      division == null &&
      district == null &&
      upazila == null &&
      postalCode == null &&
      (streetAddress == null || streetAddress!.trim().isEmpty);

  /// Returns a human-readable single-line formatted address.
  String formattedAddress({
    BdLanguage language = BdLanguage.english,
    bool includeStreet = true,
    bool includePostalCode = true,
  }) {
    final parts = <String>[];

    if (includeStreet &&
        streetAddress != null &&
        streetAddress!.trim().isNotEmpty) {
      parts.add(streetAddress!.trim());
    }
    if (upazila != null) {
      parts.add(upazila!.displayName(language));
    }
    if (district != null) {
      parts.add(district!.displayName(language));
    }
    if (division != null) {
      parts.add(division!.displayName(language));
    }

    var result = parts.join(', ');
    if (includePostalCode && postalCode != null) {
      final code = language == BdLanguage.bangla
          ? toBanglaDigits(postalCode!.code)
          : postalCode!.code;
      result = result.isEmpty ? code : '$result - $code';
    }
    return result;
  }

  /// Converts ASCII digits `0-9` into Bangla digits `০-৯`.
  static String toBanglaDigits(String input) {
    const en = '0123456789';
    const bn = '০১২৩৪৫৬৭৮৯';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final idx = en.indexOf(ch);
      buffer.write(idx >= 0 ? bn[idx] : ch);
    }
    return buffer.toString();
  }

  /// Returns a copy of this [BdAddress] with the given fields replaced.
  BdAddress copyWith({
    BdDivision? division,
    BdDistrict? district,
    BdUpazila? upazila,
    BdPostalCode? postalCode,
    String? streetAddress,
    bool clearDistrict = false,
    bool clearUpazila = false,
    bool clearPostalCode = false,
    bool clearStreetAddress = false,
  }) {
    return BdAddress(
      division: division ?? this.division,
      district: clearDistrict ? null : (district ?? this.district),
      upazila: clearUpazila ? null : (upazila ?? this.upazila),
      postalCode: clearPostalCode ? null : (postalCode ?? this.postalCode),
      streetAddress: clearStreetAddress
          ? null
          : (streetAddress ?? this.streetAddress),
    );
  }

  /// Converts this address into a JSON-serializable map.
  Map<String, dynamic> toJson() => {
        'division': division?.toJson(),
        'district': district?.toJson(),
        'upazila': upazila?.toJson(),
        'postalCode': postalCode?.toJson(),
        'streetAddress': streetAddress,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BdAddress &&
          runtimeType == other.runtimeType &&
          division == other.division &&
          district == other.district &&
          upazila == other.upazila &&
          postalCode == other.postalCode &&
          streetAddress == other.streetAddress;

  @override
  int get hashCode =>
      Object.hash(division, district, upazila, postalCode, streetAddress);

  @override
  String toString() => 'BdAddress(${formattedAddress()})';
}

/// Represents a unified search hit returned by `BdAddressService.search`.
class BdAddressSearchResult {
  /// Creates a [BdAddressSearchResult].
  const BdAddressSearchResult({
    required this.division,
    this.district,
    this.upazila,
    this.postalCode,
  });

  /// Matched or parent division.
  final BdDivision division;

  /// Matched or parent district, if applicable.
  final BdDistrict? district;

  /// Matched upazila, if applicable.
  final BdUpazila? upazila;

  /// Matched postal code, if applicable.
  final BdPostalCode? postalCode;

  /// Converts this search hit into a [BdAddress].
  BdAddress toAddress({String? streetAddress}) => BdAddress(
        division: division,
        district: district,
        upazila: upazila,
        postalCode: postalCode,
        streetAddress: streetAddress,
      );

  /// Formats the hierarchical path (e.g. `Dhaka > Dhaka > Savar`).
  String displayPath([BdLanguage language = BdLanguage.english]) {
    final segments = <String>[division.displayName(language)];
    if (district != null) segments.add(district!.displayName(language));
    if (upazila != null) segments.add(upazila!.displayName(language));
    if (postalCode != null) {
      final code = language == BdLanguage.bangla
          ? BdAddress.toBanglaDigits(postalCode!.code)
          : postalCode!.code;
      segments.add('${postalCode!.displaySubOffice(language)} ($code)');
    }
    return segments.join(' › ');
  }
}

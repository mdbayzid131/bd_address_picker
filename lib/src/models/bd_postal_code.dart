import 'bd_language.dart';

/// Represents a Bangladesh postal code and its corresponding post office.
class BdPostalCode {
  /// Creates a [BdPostalCode] instance.
  const BdPostalCode({
    required this.code,
    required this.divisionEn,
    required this.divisionBn,
    required this.districtEn,
    required this.districtBn,
    required this.thanaEn,
    required this.thanaBn,
    required this.subOfficeEn,
    required this.subOfficeBn,
  });

  /// Creates a [BdPostalCode] from a JSON map.
  factory BdPostalCode.fromJson(Map<String, dynamic> json) {
    return BdPostalCode(
      code: json['code'] as String,
      divisionEn: json['divisionEn'] as String,
      divisionBn: json['divisionBn'] as String,
      districtEn: json['districtEn'] as String,
      districtBn: json['districtBn'] as String,
      thanaEn: json['thanaEn'] as String,
      thanaBn: json['thanaBn'] as String,
      subOfficeEn: json['subOfficeEn'] as String,
      subOfficeBn: json['subOfficeBn'] as String,
    );
  }

  /// 4-digit Bangladesh postal code (e.g. `'1209'`).
  final String code;

  /// Division name in English.
  final String divisionEn;

  /// Division name in Bangla.
  final String divisionBn;

  /// District name in English.
  final String districtEn;

  /// District name in Bangla.
  final String districtBn;

  /// Thana / Upazila name in English.
  final String thanaEn;

  /// Thana / Upazila name in Bangla.
  final String thanaBn;

  /// Post office / sub-office name in English.
  final String subOfficeEn;

  /// Post office / sub-office name in Bangla.
  final String subOfficeBn;

  /// Returns the formatted sub-office label according to [language].
  String displaySubOffice([BdLanguage language = BdLanguage.english]) =>
      language.format(subOfficeEn, subOfficeBn);

  /// Converts this postal code entry into a JSON-serializable map.
  Map<String, dynamic> toJson() => {
        'code': code,
        'divisionEn': divisionEn,
        'divisionBn': divisionBn,
        'districtEn': districtEn,
        'districtBn': districtBn,
        'thanaEn': thanaEn,
        'thanaBn': thanaBn,
        'subOfficeEn': subOfficeEn,
        'subOfficeBn': subOfficeBn,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BdPostalCode &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          subOfficeEn == other.subOfficeEn;

  @override
  int get hashCode => Object.hash(code, subOfficeEn);

  @override
  String toString() => 'BdPostalCode(code: $code, subOfficeEn: $subOfficeEn)';
}

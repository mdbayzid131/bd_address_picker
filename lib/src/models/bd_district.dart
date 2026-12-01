import 'bd_language.dart';

/// Represents one of the 64 administrative districts (Zila) of Bangladesh.
class BdDistrict {
  /// Creates a [BdDistrict] instance.
  const BdDistrict({
    required this.id,
    required this.divisionId,
    required this.nameEn,
    required this.nameBn,
    required this.bbsCode,
    required this.latitude,
    required this.longitude,
  });

  /// Creates a [BdDistrict] from a JSON map.
  factory BdDistrict.fromJson(Map<String, dynamic> json) {
    return BdDistrict(
      id: json['id'] as String,
      divisionId: json['divisionId'] as String,
      nameEn: json['nameEn'] as String,
      nameBn: json['nameBn'] as String,
      bbsCode: (json['bbsCode'] as String?) ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Unique district identifier.
  final String id;

  /// Parent division identifier matching [BdDivision.id].
  final String divisionId;

  /// District name in English (e.g. `'Cumilla'`).
  final String nameEn;

  /// District name in Bangla (e.g. `'কুমিল্লা'`).
  final String nameBn;

  /// Bangladesh Bureau of Statistics (BBS) geocode.
  final String bbsCode;

  /// Approximate center latitude of the district.
  final double latitude;

  /// Approximate center longitude of the district.
  final double longitude;

  /// Returns the formatted name according to [language].
  String displayName([BdLanguage language = BdLanguage.english]) =>
      language.format(nameEn, nameBn);

  /// Converts this district into a JSON-serializable map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'divisionId': divisionId,
        'nameEn': nameEn,
        'nameBn': nameBn,
        'bbsCode': bbsCode,
        'latitude': latitude,
        'longitude': longitude,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BdDistrict && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'BdDistrict(id: $id, divisionId: $divisionId, nameEn: $nameEn)';
}

import 'bd_language.dart';

/// Represents an administrative Upazila or Thana in Bangladesh.
class BdUpazila {
  /// Creates a [BdUpazila] instance.
  const BdUpazila({
    required this.id,
    required this.districtId,
    required this.nameEn,
    required this.nameBn,
    required this.bbsCode,
    required this.latitude,
    required this.longitude,
  });

  /// Creates a [BdUpazila] from a JSON map.
  factory BdUpazila.fromJson(Map<String, dynamic> json) {
    return BdUpazila(
      id: json['id'] as String,
      districtId: json['districtId'] as String,
      nameEn: json['nameEn'] as String,
      nameBn: json['nameBn'] as String,
      bbsCode: (json['bbsCode'] as String?) ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Unique upazila identifier.
  final String id;

  /// Parent district identifier matching [BdDistrict.id].
  final String districtId;

  /// Upazila name in English (e.g. `'Savar'`).
  final String nameEn;

  /// Upazila name in Bangla (e.g. `'সাভার'`).
  final String nameBn;

  /// Bangladesh Bureau of Statistics (BBS) geocode.
  final String bbsCode;

  /// Approximate center latitude of the upazila.
  final double latitude;

  /// Approximate center longitude of the upazila.
  final double longitude;

  /// Returns the formatted name according to [language].
  String displayName([BdLanguage language = BdLanguage.english]) =>
      language.format(nameEn, nameBn);

  /// Converts this upazila into a JSON-serializable map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'districtId': districtId,
        'nameEn': nameEn,
        'nameBn': nameBn,
        'bbsCode': bbsCode,
        'latitude': latitude,
        'longitude': longitude,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BdUpazila && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'BdUpazila(id: $id, districtId: $districtId, nameEn: $nameEn)';
}

import 'bd_language.dart';

/// Represents one of the 8 administrative divisions of Bangladesh.
class BdDivision {
  /// Creates a [BdDivision] instance.
  const BdDivision({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.bbsCode,
    required this.latitude,
    required this.longitude,
  });

  /// Creates a [BdDivision] from a JSON map.
  factory BdDivision.fromJson(Map<String, dynamic> json) {
    return BdDivision(
      id: json['id'] as String,
      nameEn: json['nameEn'] as String,
      nameBn: json['nameBn'] as String,
      bbsCode: (json['bbsCode'] as String?) ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Unique division identifier (e.g. `'6'` for Dhaka).
  final String id;

  /// Division name in English (e.g. `'Dhaka'`).
  final String nameEn;

  /// Division name in Bangla (e.g. `'ঢাকা'`).
  final String nameBn;

  /// Bangladesh Bureau of Statistics (BBS) geocode (e.g. `'BD30'`).
  final String bbsCode;

  /// Approximate center latitude of the division.
  final double latitude;

  /// Approximate center longitude of the division.
  final double longitude;

  /// Returns the formatted name according to [language].
  String displayName([BdLanguage language = BdLanguage.english]) =>
      language.format(nameEn, nameBn);

  /// Converts this division into a JSON-serializable map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'nameEn': nameEn,
        'nameBn': nameBn,
        'bbsCode': bbsCode,
        'latitude': latitude,
        'longitude': longitude,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BdDivision && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'BdDivision(id: $id, nameEn: $nameEn, nameBn: $nameBn)';
}

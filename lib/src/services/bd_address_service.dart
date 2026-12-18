import '../data/districts_data.dart';
import '../data/divisions_data.dart';
import '../data/postcodes_data.dart';
import '../data/upazilas_data.dart';
import '../models/bd_address.dart';
import '../models/bd_district.dart';
import '../models/bd_division.dart';
import '../models/bd_postal_code.dart';
import '../models/bd_upazila.dart';

/// Offline query, lookup, and search service for Bangladesh addresses.
///
/// Provides access to all 8 divisions, 64 districts, 539 upazilas, and
/// 1,342 postal codes in both English and Bangla without any network calls.
class BdAddressService {
  const BdAddressService._();

  /// Common spelling aliases (old ↔ new official spellings).
  static const Map<String, String> _spellingAliases = {
    'chittagong': 'chattogram',
    'comilla': 'cumilla',
    'bogra': 'bogura',
    'jessore': 'jashore',
    'barisal': 'barishal',
    'chapai nawabganj': 'chapainawabganj',
    'nawabganj': 'chapainawabganj',
    'jhalokathi': 'jhalokati',
    'maulvibazar': 'moulvibazar',
    'netrokona': 'netrakona',
    'brahmanbaria': 'brahamanbaria',
    'khagrachari': 'khagrachhari',
    'bandarban sadar': 'bandarban',
  };

  /// Returns all 8 administrative divisions of Bangladesh.
  static List<BdDivision> getDivisions() =>
      List<BdDivision>.unmodifiable(bdDivisionsData);

  /// Returns all districts belonging to [divisionId].
  static List<BdDistrict> getDistrictsByDivision(String divisionId) =>
      bdDistrictsData
          .where((d) => d.divisionId == divisionId)
          .toList(growable: false);

  /// Returns all upazilas belonging to [districtId].
  static List<BdUpazila> getUpazilasByDistrict(String districtId) =>
      bdUpazilasData
          .where((u) => u.districtId == districtId)
          .toList(growable: false);

  /// Returns postal codes filtered optionally by [district] and/or [upazila].
  static List<BdPostalCode> getPostalCodes({
    BdDistrict? district,
    BdUpazila? upazila,
  }) {
    if (district == null && upazila == null) {
      return List<BdPostalCode>.unmodifiable(bdPostcodesData);
    }

    final districtKey = district != null ? _normalize(district.nameEn) : null;
    final upazilaKey = upazila != null ? _normalize(upazila.nameEn) : null;

    final matches = bdPostcodesData.where((pc) {
      final pcDist = _normalize(pc.districtEn);
      final pcThana = _normalize(pc.thanaEn);
      final distMatch = districtKey == null ||
          pcDist == districtKey ||
          pcDist.contains(districtKey) ||
          districtKey.contains(pcDist);
      if (!distMatch) return false;
      if (upazilaKey == null) return true;
      return pcThana == upazilaKey ||
          pcThana.contains(upazilaKey) ||
          upazilaKey.contains(pcThana);
    }).toList(growable: false);

    // If no exact thana-level postal code matched, fall back to district postal codes.
    if (matches.isEmpty && districtKey != null && upazilaKey != null) {
      return bdPostcodesData.where((pc) {
        final pcDist = _normalize(pc.districtEn);
        return pcDist == districtKey ||
            pcDist.contains(districtKey) ||
            districtKey.contains(pcDist);
      }).toList(growable: false);
    }

    return matches;
  }

  /// Finds a division by its [id], or `null` if not found.
  static BdDivision? getDivisionById(String id) {
    for (final d in bdDivisionsData) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Finds a district by its [id], or `null` if not found.
  static BdDistrict? getDistrictById(String id) {
    for (final d in bdDistrictsData) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Finds an upazila by its [id], or `null` if not found.
  static BdUpazila? getUpazilaById(String id) {
    for (final u in bdUpazilasData) {
      if (u.id == id) return u;
    }
    return null;
  }

  /// Reverse-lookups a 4-digit postal [code] (supports ASCII or Bangla digits).
  static List<BdAddressSearchResult> findByPostalCode(String code) {
    final normalizedCode = _toAsciiDigits(code.trim());
    if (normalizedCode.isEmpty) return const [];

    final matches = bdPostcodesData
        .where((pc) => pc.code == normalizedCode)
        .toList(growable: false);

    return matches.map(_resolvePostalCode).toList(growable: false);
  }

  /// Searches across divisions, districts, upazilas, and postal codes.
  ///
  /// Supports English, Bangla, postal code digits, and common old/new
  /// spelling variants (e.g. `Chittagong` ↔ `Chattogram`).
  ///
  /// Returns no results when [limit] is zero or negative.
  static List<BdAddressSearchResult> search(
    String query, {
    int limit = 25,
  }) {
    final trimmed = query.trim();
    if (trimmed.isEmpty || limit <= 0) return const [];

    final asciiDigits = _toAsciiDigits(trimmed);
    final isNumeric = RegExp(r'^\d+$').hasMatch(asciiDigits);
    final normQuery = _normalize(trimmed);
    final results = <BdAddressSearchResult>[];

    if (isNumeric) {
      for (final pc in bdPostcodesData) {
        if (pc.code.startsWith(asciiDigits)) {
          results.add(_resolvePostalCode(pc));
          if (results.length >= limit) return results;
        }
      }
      return results;
    }

    for (final upazila in bdUpazilasData) {
      if (_matchesText(upazila.nameEn, upazila.nameBn, normQuery, trimmed)) {
        final district = getDistrictById(upazila.districtId);
        final division =
            district != null ? getDivisionById(district.divisionId) : null;
        if (division != null) {
          results.add(
            BdAddressSearchResult(
              division: division,
              district: district,
              upazila: upazila,
            ),
          );
          if (results.length >= limit) return results;
        }
      }
    }

    for (final district in bdDistrictsData) {
      if (_matchesText(district.nameEn, district.nameBn, normQuery, trimmed)) {
        final division = getDivisionById(district.divisionId);
        if (division != null) {
          results.add(
            BdAddressSearchResult(division: division, district: district),
          );
          if (results.length >= limit) return results;
        }
      }
    }

    for (final division in bdDivisionsData) {
      if (_matchesText(division.nameEn, division.nameBn, normQuery, trimmed)) {
        results.add(BdAddressSearchResult(division: division));
        if (results.length >= limit) return results;
      }
    }

    for (final pc in bdPostcodesData) {
      if (_matchesText(pc.subOfficeEn, pc.subOfficeBn, normQuery, trimmed)) {
        results.add(_resolvePostalCode(pc));
        if (results.length >= limit) return results;
      }
    }

    return results;
  }

  /// Checks whether [itemEn] or [itemBn] matches [query], respecting aliases.
  static bool matchesQuery(String itemEn, String itemBn, String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return true;
    return _matchesText(itemEn, itemBn, _normalize(trimmed), trimmed);
  }

  static BdAddressSearchResult _resolvePostalCode(BdPostalCode pc) {
    final divKey = _normalize(pc.divisionEn);
    final distKey = _normalize(pc.districtEn);
    final thanaKey = _normalize(pc.thanaEn);

    final division = bdDivisionsData.firstWhere(
      (d) => _normalize(d.nameEn) == divKey,
      orElse: () => bdDivisionsData.first,
    );

    BdDistrict? district;
    for (final d in bdDistrictsData) {
      if (_normalize(d.nameEn) == distKey) {
        district = d;
        break;
      }
    }

    BdUpazila? upazila;
    if (district != null) {
      for (final u in bdUpazilasData) {
        if (u.districtId == district.id &&
            (_normalize(u.nameEn) == thanaKey ||
                _normalize(u.nameEn).contains(thanaKey) ||
                thanaKey.contains(_normalize(u.nameEn)))) {
          upazila = u;
          break;
        }
      }
    }

    return BdAddressSearchResult(
      division: division,
      district: district,
      upazila: upazila,
      postalCode: pc,
    );
  }

  static bool _matchesText(
    String en,
    String bn,
    String normQuery,
    String rawQuery,
  ) {
    final normEn = _normalize(en);
    if (normEn.contains(normQuery)) return true;
    if (bn.contains(rawQuery)) return true;
    return false;
  }

  static String _normalize(String input) {
    var lower = _toAsciiDigits(input).toLowerCase().trim().replaceAll("'", '');
    for (final entry in _spellingAliases.entries) {
      if (lower == entry.key || lower.contains(entry.key)) {
        lower = lower.replaceAll(entry.key, entry.value);
      }
    }
    return lower;
  }

  static String _toAsciiDigits(String input) {
    const bn = '০১২৩৪৫৬৭৮৯';
    const en = '0123456789';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final idx = bn.indexOf(ch);
      buffer.write(idx >= 0 ? en[idx] : ch);
    }
    return buffer.toString();
  }
}

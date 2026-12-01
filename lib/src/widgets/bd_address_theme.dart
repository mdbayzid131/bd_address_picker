// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/bd_language.dart';

/// Visual styling and localized label configuration for [BdAddressPicker].
class BdAddressTheme {
  /// Creates a [BdAddressTheme] with optional overrides.
  const BdAddressTheme({
    this.primaryColor,
    this.backgroundColor,
    this.fieldBackgroundColor,
    this.borderColor,
    this.focusedBorderColor,
    this.textColor,
    this.hintColor,
    this.borderRadius = 12.0,
    this.borderWidth = 1.0,
    this.spacing = 12.0,
    this.fieldPadding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 14,
    ),
    this.showClearButton = true,
    this.divisionIcon = Icons.map_outlined,
    this.districtIcon = Icons.location_city_outlined,
    this.upazilaIcon = Icons.place_outlined,
    this.postalCodeIcon = Icons.markunread_mailbox_outlined,
    this.streetIcon = Icons.home_outlined,
    this.labelStyle,
    this.textStyle,
    this.hintStyle,
    this.divisionLabel,
    this.districtLabel,
    this.upazilaLabel,
    this.postalCodeLabel,
    this.streetAddressLabel,
    this.quickSearchHint,
    this.searchHint,
    this.noResultsText,
  });

  /// Accent color for icons, active indicators, and focus borders.
  final Color? primaryColor;

  /// Background color of modal bottom sheets and dialogs.
  final Color? backgroundColor;

  /// Background color of selector fields.
  final Color? fieldBackgroundColor;

  /// Default border color of selector fields.
  final Color? borderColor;

  /// Border color when a field is active or focused.
  final Color? focusedBorderColor;

  /// Primary text color inside fields and lists.
  final Color? textColor;

  /// Placeholder/hint text color.
  final Color? hintColor;

  /// Corner radius for fields, sheets, and dialogs.
  final double borderRadius;

  /// Border stroke width for selector fields.
  final double borderWidth;

  /// Vertical spacing between cascading address fields.
  final double spacing;

  /// Internal padding of each selector field.
  final EdgeInsetsGeometry fieldPadding;

  /// Whether to show a quick clear icon on selected fields.
  final bool showClearButton;

  /// Icon displayed in the Division selector field.
  final IconData divisionIcon;

  /// Icon displayed in the District selector field.
  final IconData districtIcon;

  /// Icon displayed in the Upazila / Thana selector field.
  final IconData upazilaIcon;

  /// Icon displayed in the Postal Code selector field.
  final IconData postalCodeIcon;

  /// Icon displayed in the Street Address text field.
  final IconData streetIcon;

  /// Text style for field labels.
  final TextStyle? labelStyle;

  /// Text style for selected values.
  final TextStyle? textStyle;

  /// Text style for placeholder hints.
  final TextStyle? hintStyle;

  /// Custom label for the Division field.
  final String? divisionLabel;

  /// Custom label for the District field.
  final String? districtLabel;

  /// Custom label for the Upazila field.
  final String? upazilaLabel;

  /// Custom label for the Postal Code field.
  final String? postalCodeLabel;

  /// Custom label for the Street Address field.
  final String? streetAddressLabel;

  /// Custom hint for the quick-search bar.
  final String? quickSearchHint;

  /// Custom hint for modal search inputs.
  final String? searchHint;

  /// Custom text when no search results match.
  final String? noResultsText;

  /// Returns the effective division label for [language].
  String resolveDivisionLabel(BdLanguage language) =>
      divisionLabel ??
      (language == BdLanguage.bangla ? 'বিভাগ' : 'Division');

  /// Returns the effective district label for [language].
  String resolveDistrictLabel(BdLanguage language) =>
      districtLabel ??
      (language == BdLanguage.bangla ? 'জেলা' : 'District');

  /// Returns the effective upazila label for [language].
  String resolveUpazilaLabel(BdLanguage language) =>
      upazilaLabel ??
      (language == BdLanguage.bangla ? 'উপজেলা / থানা' : 'Upazila / Thana');

  /// Returns the effective postal code label for [language].
  String resolvePostalCodeLabel(BdLanguage language) =>
      postalCodeLabel ??
      (language == BdLanguage.bangla ? 'পোস্টাল কোড' : 'Postal Code');

  /// Returns the effective street address label for [language].
  String resolveStreetLabel(BdLanguage language) =>
      streetAddressLabel ??
      (language == BdLanguage.bangla
          ? 'বাসা / রোড / এলাকা'
          : 'House / Road / Area');

  /// Returns the effective quick-search hint for [language].
  String resolveQuickSearchHint(BdLanguage language) =>
      quickSearchHint ??
      (language == BdLanguage.bangla
          ? 'উপজেলা, জেলা বা পোস্টকোড দিয়ে খুঁজুন...'
          : 'Quick search by upazila, district, or postcode...');

  /// Returns the effective modal search hint for [language].
  String resolveSearchHint(BdLanguage language) =>
      searchHint ??
      (language == BdLanguage.bangla ? 'খুঁজুন...' : 'Search...');

  /// Returns the effective empty-results message for [language].
  String resolveNoResultsText(BdLanguage language) =>
      noResultsText ??
      (language == BdLanguage.bangla
          ? 'কোনো ফলাফল পাওয়া যায়নি'
          : 'No matching results found');
}

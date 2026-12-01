/// Language options for displaying Bangladesh administrative names and labels.
enum BdLanguage {
  /// Display names in English only (e.g. `Dhaka`).
  english,

  /// Display names in Bangla only (e.g. `ঢাকা`).
  bangla,

  /// Display names in both English and Bangla (e.g. `Dhaka (ঢাকা)`).
  both;

  /// Formats a bilingual pair according to the selected [BdLanguage].
  String format(String nameEn, String nameBn) {
    return switch (this) {
      BdLanguage.english => nameEn,
      BdLanguage.bangla => nameBn,
      BdLanguage.both => '$nameEn ($nameBn)',
    };
  }
}

/// Presentation mode for selecting an address level in [BdAddressPicker].
enum BdPickerMode {
  /// Opens a searchable modal bottom sheet (ideal for mobile).
  bottomSheet,

  /// Renders an inline material dropdown menu.
  dropdown,

  /// Opens a searchable dialog popup (ideal for desktop/web/tablet).
  dialog,
}

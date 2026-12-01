# bd_address_picker

[![pub package](https://img.shields.io/pub/v/bd_address_picker.svg)](https://pub.dev/packages/bd_address_picker)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/platform-android%20%7C%20ios%20%7C%20web%20%7C%20windows%20%7C%20macos%20%7C%20linux-blue.svg)](https://pub.dev/packages/bd_address_picker)

An **offline-first, bilingual (English & বাংলা)** Bangladesh address picker for Flutter — featuring all **8 divisions**, **64 districts**, **539 upazilas & Dhaka metro thanas**, and **1,342 verified postal codes** with **zero external dependencies**.

Works on **all 6 Flutter platforms**: Android, iOS, Web, Windows, macOS, and Linux.

---

## Screenshots & Demo

| Light / English (Sheet) | Dark Gold / বাংলা (Dropdown) | Bilingual / Both | JSON Output |
| :---: | :---: | :---: | :---: |
| ![Light English](https://raw.githubusercontent.com/mdbayzid131/bd_address_picker/main/screenshots/flutter_01.png) | ![Dark Gold Bangla](https://raw.githubusercontent.com/mdbayzid131/bd_address_picker/main/screenshots/flutter_03.png) | ![Bilingual Both](https://raw.githubusercontent.com/mdbayzid131/bd_address_picker/main/screenshots/flutter_04.png) | ![JSON Output](https://raw.githubusercontent.com/mdbayzid131/bd_address_picker/main/screenshots/flutter_02.png) |

### Interactive Demo

![BD Address Picker Demo](https://raw.githubusercontent.com/mdbayzid131/bd_address_picker/main/screenshots/demo.gif)

---

## Features

| Feature | Details |
| :--- | :--- |
| **100% Offline Dataset** | 8 Divisions, 64 Districts, 539 Upazilas & Dhaka Metro Thanas (with coordinates), and 1,342 Postal Codes. |
| **Bilingual Display** | Switch seamlessly between `BdLanguage.english`, `BdLanguage.bangla`, or `BdLanguage.both` (`Dhaka (ঢাকা)`). |
| **3 UI Modes** | Searchable `BdPickerMode.bottomSheet`, inline `BdPickerMode.dropdown`, and `BdPickerMode.dialog`. |
| **1-Tap Quick Search** | Search any upazila, thana, district, post office, or 4-digit postal code (`1209` or `১২০৯`) to auto-fill the full hierarchy. |
| **Old ↔ New Aliases** | Searching `Chittagong`, `Comilla`, `Bogra`, `Jessore`, or `Barisal` matches `Chattogram`, `Cumilla`, `Bogura`, `Jashore`, and `Barishal`. |
| **Form & Controller** | Includes `BdAddressFormField` for `Form` validation and `BdAddressController` for programmatic updates. |
| **Full Theme Control** | Customize colors, border radius/width, padding, icons, labels, and clear buttons via `BdAddressTheme`. |
| **Headless API** | Query divisions, districts, upazilas, and postal codes directly via `BdAddressService` for custom UIs. |
| **JSON Ready** | Built-in `toJson()` / `fromJson()` and `formattedAddress()` helpers. |

---

## Getting Started

Add `bd_address_picker` to your `pubspec.yaml`:

```yaml
dependencies:
  bd_address_picker: ^0.1.0
```

Or install via CLI:

```bash
flutter pub add bd_address_picker
```

No platform-specific permissions or native setup required.

---

## Usage

### 1. Drop-in Address Picker Widget

```dart
import 'package:bd_address_picker/bd_address_picker.dart';
import 'package:flutter/material.dart';

BdAddressPicker(
  language: BdLanguage.both, // english, bangla, or both
  mode: BdPickerMode.bottomSheet, // bottomSheet, dropdown, or dialog
  showQuickSearch: true,
  showPostalCode: true,
  showStreetAddress: true,
  onChanged: (BdAddress address) {
    debugPrint(address.formattedAddress());
    debugPrint('${address.toJson()}');
  },
)
```

### 2. Inside a Flutter `Form` with Validation

```dart
BdAddressFormField(
  language: BdLanguage.bangla,
  showStreetAddress: true,
  validator: (address) {
    if (address == null || !address.isComplete) {
      return 'অনুগ্রহ করে বিভাগ, জেলা এবং উপজেলা নির্বাচন করুন';
    }
    return null;
  },
)
```

### 3. Programmatic Control (`BdAddressController`)

```dart
final controller = BdAddressController();

// Pre-fill by postal code or search query
final hits = BdAddressService.findByPostalCode('1209');
if (hits.isNotEmpty) {
  controller.applySearchResult(hits.first);
}

// Clear selection
controller.clear();
```

### 4. Custom Theme (`BdAddressTheme`)

```dart
BdAddressPicker(
  theme: BdAddressTheme(
    primaryColor: const Color(0xFF006A4E),
    borderRadius: 14,
    borderWidth: 1.2,
    showClearButton: true,
    divisionIcon: Icons.public,
    districtIcon: Icons.location_city,
    upazilaIcon: Icons.place,
    divisionLabel: 'Select Division',
    districtLabel: 'Select District',
    upazilaLabel: 'Select Upazila / Thana',
  ),
)
```

### 5. Headless Data & Lookup (`BdAddressService`)

```dart
// Get all 8 divisions
final divisions = BdAddressService.getDivisions();

// Get districts by division ID
final districts = BdAddressService.getDistrictsByDivision('6');

// Get upazilas & metro thanas by district ID
final upazilas = BdAddressService.getUpazilasByDistrict('47');

// Reverse lookup by postal code (supports English & Bangla digits)
final results = BdAddressService.findByPostalCode('১২০৯');

// Search across all levels (supports English, Bangla, aliases, postcodes)
final hits = BdAddressService.search('Chittagong');
```

---

## Contributing

Contributions, bug reports, and feature requests are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT License — see [LICENSE](LICENSE) for details.

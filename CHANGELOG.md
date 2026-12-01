## 0.1.0

* Initial release of `bd_address_picker`.
* Added complete offline Bangladesh administrative dataset: 8 divisions, 64 districts, 539 upazilas (including 44 Dhaka Metro Thanas), and 1,342 verified postal codes in English and Bangla.
* Added `BdAddressService` for headless queries, postal code reverse lookup (supporting English and Bangla digits), and alias-aware search (e.g. `Chittagong` ↔ `Chattogram`, `Comilla` ↔ `Cumilla`, `Khagrachari` ↔ `Khagrachhari`).
* Added `BdAddressPicker` and `BdAddressFormField` widgets supporting `bottomSheet`, `dropdown`, and `dialog` modes, 1-tap quick search, optional postal code, optional street address, and `BdAddressTheme` customization (colors, borders, icons, labels, and clear buttons).
* Added `BdAddressController` for programmatic address control and JSON serialization (`toJson` / `fromJson`).

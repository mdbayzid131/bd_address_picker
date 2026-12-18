// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/bd_address.dart';
import '../models/bd_district.dart';
import '../models/bd_division.dart';
import '../models/bd_language.dart';
import '../models/bd_postal_code.dart';
import '../models/bd_upazila.dart';
import '../services/bd_address_service.dart';
import 'bd_address_controller.dart';
import 'bd_address_theme.dart';
import 'bd_picker_sheets.dart';

/// A cascading, bilingual Bangladesh address picker widget.
///
/// Supports Division → District → Upazila/Thana → optional Postal Code and
/// Street Address fields, with bottom sheet, dropdown, and dialog modes.
class BdAddressPicker extends StatefulWidget {
  /// Creates a [BdAddressPicker].
  const BdAddressPicker({
    super.key,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.language = BdLanguage.english,
    this.mode = BdPickerMode.bottomSheet,
    this.theme = const BdAddressTheme(),
    this.showQuickSearch = true,
    this.showPostalCode = true,
    this.showStreetAddress = false,
    this.enabled = true,
  });

  /// Optional external controller to read or programmatically update the address.
  final BdAddressController? controller;

  /// Initial address when [controller] is not provided.
  final BdAddress? initialValue;

  /// Called whenever any part of the address changes.
  final ValueChanged<BdAddress>? onChanged;

  /// Display language for administrative names and field labels.
  final BdLanguage language;

  /// Selection UI presentation mode (`bottomSheet`, `dropdown`, or `dialog`).
  final BdPickerMode mode;

  /// Visual theme and label customization.
  final BdAddressTheme theme;

  /// Whether to show the 1-tap quick search bar at the top.
  final bool showQuickSearch;

  /// Whether to show the Postal Code selector field.
  final bool showPostalCode;

  /// Whether to show an optional House / Road / Area text input.
  final bool showStreetAddress;

  /// Whether user interaction is enabled.
  final bool enabled;

  @override
  State<BdAddressPicker> createState() => _BdAddressPickerState();
}

class _BdAddressPickerState extends State<BdAddressPicker> {
  late BdAddressController _controller;
  late bool _ownsController;
  late TextEditingController _streetController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? BdAddressController(widget.initialValue);
    _streetController =
        TextEditingController(text: _controller.value.streetAddress ?? '');
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant BdAddressPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _controller.removeListener(_onControllerChanged);
      if (_ownsController) _controller.dispose();
      _ownsController = widget.controller == null;
      _controller =
          widget.controller ?? BdAddressController(widget.initialValue);
      _controller.addListener(_onControllerChanged);
      _syncStreetText();
    }
  }

  void _onControllerChanged() {
    _syncStreetText();
    if (mounted) setState(() {});
    widget.onChanged?.call(_controller.value);
  }

  void _syncStreetText() {
    final target = _controller.value.streetAddress ?? '';
    if (_streetController.text != target) {
      _streetController.text = target;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    if (_ownsController) _controller.dispose();
    _streetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final address = _controller.value;
    final divisions = BdAddressService.getDivisions();
    final districts = address.division != null
        ? BdAddressService.getDistrictsByDivision(address.division!.id)
        : const <BdDistrict>[];
    final upazilas = address.district != null
        ? BdAddressService.getUpazilasByDistrict(address.district!.id)
        : const <BdUpazila>[];
    final postalCodes = address.district != null
        ? BdAddressService.getPostalCodes(
            district: address.district,
            upazila: address.upazila,
          )
        : const <BdPostalCode>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showQuickSearch) ...[
          _buildQuickSearchBar(context),
          SizedBox(height: widget.theme.spacing),
        ],
        _buildSelector<BdDivision>(
          context: context,
          label: widget.theme.resolveDivisionLabel(widget.language),
          icon: widget.theme.divisionIcon,
          items: divisions,
          selected: address.division,
          enabled: widget.enabled,
          labelBuilder: (d) => d.displayName(widget.language),
          filterBuilder: (d, q) =>
              BdAddressService.matchesQuery(d.nameEn, d.nameBn, q),
          onSelected: _controller.selectDivision,
        ),
        SizedBox(height: widget.theme.spacing),
        _buildSelector<BdDistrict>(
          context: context,
          label: widget.theme.resolveDistrictLabel(widget.language),
          icon: widget.theme.districtIcon,
          items: districts,
          selected: address.district,
          enabled: widget.enabled && address.division != null,
          labelBuilder: (d) => d.displayName(widget.language),
          filterBuilder: (d, q) =>
              BdAddressService.matchesQuery(d.nameEn, d.nameBn, q),
          onSelected: _controller.selectDistrict,
        ),
        SizedBox(height: widget.theme.spacing),
        _buildSelector<BdUpazila>(
          context: context,
          label: widget.theme.resolveUpazilaLabel(widget.language),
          icon: widget.theme.upazilaIcon,
          items: upazilas,
          selected: address.upazila,
          enabled: widget.enabled && address.district != null,
          labelBuilder: (u) => u.displayName(widget.language),
          filterBuilder: (u, q) =>
              BdAddressService.matchesQuery(u.nameEn, u.nameBn, q),
          onSelected: _controller.selectUpazila,
        ),
        if (widget.showPostalCode) ...[
          SizedBox(height: widget.theme.spacing),
          _buildSelector<BdPostalCode>(
            context: context,
            label: widget.theme.resolvePostalCodeLabel(widget.language),
            icon: widget.theme.postalCodeIcon,
            items: postalCodes,
            selected: address.postalCode,
            enabled: widget.enabled && address.district != null,
            labelBuilder: (p) {
              final code = widget.language == BdLanguage.bangla
                  ? BdAddress.toBanglaDigits(p.code)
                  : p.code;
              return '${p.displaySubOffice(widget.language)} ($code)';
            },
            subtitleBuilder: (p) => widget.language == BdLanguage.bangla
                ? p.thanaBn
                : p.thanaEn,
            filterBuilder: (p, q) =>
                BdAddressService.matchesQuery(p.code, '', q) ||
                BdAddressService.matchesQuery(
                  p.subOfficeEn,
                  p.subOfficeBn,
                  q,
                ) ||
                BdAddressService.matchesQuery(p.thanaEn, p.thanaBn, q),
            onSelected: _controller.selectPostalCode,
          ),
        ],
        if (widget.showStreetAddress) ...[
          SizedBox(height: widget.theme.spacing),
          TextField(
            controller: _streetController,
            enabled: widget.enabled,
            onChanged: _controller.setStreetAddress,
            style: widget.theme.textStyle,
            decoration: InputDecoration(
              labelText: widget.theme.resolveStreetLabel(widget.language),
              prefixIcon: Icon(
                widget.theme.streetIcon,
                color: widget.theme.primaryColor ??
                    Theme.of(context).colorScheme.primary,
              ),
              filled: widget.theme.fieldBackgroundColor != null,
              fillColor: widget.theme.fieldBackgroundColor,
              contentPadding: widget.theme.fieldPadding,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.theme.borderRadius),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuickSearchBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final primary = widget.theme.primaryColor ?? cs.primary;

    return InkWell(
      onTap: widget.enabled
          ? () async {
              final hit = await showBdQuickSearchModal(
                context: context,
                language: widget.language,
                theme: widget.theme,
              );
              if (hit != null) {
                _controller.applySearchResult(hit);
              }
            }
          : null,
      borderRadius: BorderRadius.circular(widget.theme.borderRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(widget.theme.borderRadius),
          border: Border.all(color: primary.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            Icon(Icons.search, size: 20, color: primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.theme.resolveQuickSearchHint(widget.language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: widget.theme.hintStyle ??
                    TextStyle(
                      color: primary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelector<T>({
    required BuildContext context,
    required String label,
    required IconData icon,
    required List<T> items,
    required T? selected,
    required bool enabled,
    required String Function(T item) labelBuilder,
    required bool Function(T item, String query) filterBuilder,
    required ValueChanged<T?> onSelected,
    String Function(T item)? subtitleBuilder,
  }) {
    final cs = Theme.of(context).colorScheme;
    final primary = widget.theme.primaryColor ?? cs.primary;
    final borderColor = widget.theme.borderColor ?? cs.outlineVariant;

    if (widget.mode == BdPickerMode.dropdown) {
      return DropdownButtonFormField<T>(
        initialValue: items.contains(selected) ? selected : null,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: widget.theme.labelStyle,
          prefixIcon: Icon(icon, color: enabled ? primary : cs.outline),
          filled: widget.theme.fieldBackgroundColor != null,
          fillColor: widget.theme.fieldBackgroundColor,
          contentPadding: widget.theme.fieldPadding,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.theme.borderRadius),
            borderSide: BorderSide(
              color: borderColor,
              width: widget.theme.borderWidth,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.theme.borderRadius),
            borderSide: BorderSide(
              color: borderColor,
              width: widget.theme.borderWidth,
            ),
          ),
        ),
        items: items
            .map(
              (item) => DropdownMenuItem<T>(
                value: item,
                child: Text(
                  labelBuilder(item),
                  overflow: TextOverflow.ellipsis,
                  style: widget.theme.textStyle,
                ),
              ),
            )
            .toList(growable: false),
        onChanged: enabled ? onSelected : null,
      );
    }

    final displayValue = selected != null ? labelBuilder(selected) : null;

    return InkWell(
      onTap: enabled
          ? () async {
              final picked = await showBdSearchablePicker<T>(
                context: context,
                title: label,
                items: items,
                selectedItem: selected,
                labelBuilder: labelBuilder,
                subtitleBuilder: subtitleBuilder,
                filterBuilder: filterBuilder,
                mode: widget.mode,
                language: widget.language,
                theme: widget.theme,
              );
              if (picked != null) {
                onSelected(picked);
              }
            }
          : null,
      borderRadius: BorderRadius.circular(widget.theme.borderRadius),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: widget.theme.labelStyle,
          enabled: enabled,
          prefixIcon: Icon(icon, color: enabled ? primary : cs.outline),
          suffixIcon: (enabled &&
                  widget.theme.showClearButton &&
                  selected != null)
              ? IconButton(
                  icon: Icon(Icons.close, size: 18, color: cs.onSurfaceVariant),
                  onPressed: () => onSelected(null),
                  tooltip: 'Clear',
                )
              : Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: enabled ? cs.onSurfaceVariant : cs.outline,
                ),
          filled: widget.theme.fieldBackgroundColor != null,
          fillColor: widget.theme.fieldBackgroundColor,
          contentPadding: widget.theme.fieldPadding,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.theme.borderRadius),
            borderSide: BorderSide(
              color: borderColor,
              width: widget.theme.borderWidth,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.theme.borderRadius),
            borderSide: BorderSide(
              color: borderColor,
              width: widget.theme.borderWidth,
            ),
          ),
        ),
        child: Text(
          displayValue ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: widget.theme.textStyle ??
              TextStyle(
                color: enabled
                    ? (widget.theme.textColor ?? cs.onSurface)
                    : cs.onSurface.withValues(alpha: 0.38),
              ),
        ),
      ),
    );
  }
}

/// A [FormField] wrapper around [BdAddressPicker] for Flutter [Form] validation.
class BdAddressFormField extends FormField<BdAddress> {
  /// Creates a [BdAddressFormField].
  BdAddressFormField({
    super.key,
    super.initialValue = const BdAddress(),
    super.validator,
    super.onSaved,
    super.autovalidateMode,
    BdAddressController? controller,
    ValueChanged<BdAddress>? onChanged,
    BdLanguage language = BdLanguage.english,
    BdPickerMode mode = BdPickerMode.bottomSheet,
    BdAddressTheme theme = const BdAddressTheme(),
    bool showQuickSearch = true,
    bool showPostalCode = true,
    bool showStreetAddress = false,
    super.enabled = true,
  }) : super(
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                BdAddressPicker(
                  controller: controller,
                  initialValue: field.value,
                  language: language,
                  mode: mode,
                  theme: theme,
                  showQuickSearch: showQuickSearch,
                  showPostalCode: showPostalCode,
                  showStreetAddress: showStreetAddress,
                  enabled: enabled,
                  onChanged: (address) {
                    field.didChange(address);
                    onChanged?.call(address);
                  },
                ),
                if (field.hasError) ...[
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      field.errorText!,
                      style: TextStyle(
                        color: Theme.of(field.context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        );
}

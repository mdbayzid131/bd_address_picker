import 'dart:convert';

import 'package:bd_address_picker/bd_address_picker.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() {
  runApp(const BdAddressExampleApp());
}

enum DemoThemePreset {
  emerald('Emerald', Color(0xFF006A4E), Brightness.light),
  indigo('Indigo', Color(0xFF3949AB), Brightness.light),
  darkGold('Dark Gold', Color(0xFFD4AF37), Brightness.dark);

  const DemoThemePreset(this.label, this.seedColor, this.brightness);
  final String label;
  final Color seedColor;
  final Brightness brightness;
}

class BdAddressExampleApp extends StatefulWidget {
  const BdAddressExampleApp({super.key});

  @override
  State<BdAddressExampleApp> createState() => _BdAddressExampleAppState();
}

class _BdAddressExampleAppState extends State<BdAddressExampleApp> {
  DemoThemePreset _preset = DemoThemePreset.emerald;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BD Address Picker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: _preset.seedColor,
        brightness: _preset.brightness,
        useMaterial3: true,
      ),
      home: AddressDemoPage(
        preset: _preset,
        onPresetChanged: (p) => setState(() => _preset = p),
      ),
    );
  }
}

class AddressDemoPage extends StatefulWidget {
  const AddressDemoPage({
    super.key,
    required this.preset,
    required this.onPresetChanged,
  });

  final DemoThemePreset preset;
  final ValueChanged<DemoThemePreset> onPresetChanged;

  @override
  State<AddressDemoPage> createState() => _AddressDemoPageState();
}

class _AddressDemoPageState extends State<AddressDemoPage> {
  final _formKey = GlobalKey<FormState>();
  final _controller = BdAddressController();

  BdLanguage _language = BdLanguage.both;
  BdPickerMode _mode = BdPickerMode.bottomSheet;
  bool _showQuickSearch = true;
  bool _showPostalCode = true;
  bool _showStreet = true;
  bool _showJson = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuickPreset(String query) {
    final hits = BdAddressService.search(query, limit: 1);
    if (hits.isNotEmpty) {
      _controller.applySearchResult(hits.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = widget.preset.brightness == Brightness.dark;

    final pickerTheme = BdAddressTheme(
      primaryColor: cs.primary,
      borderRadius: 14,
      fieldBackgroundColor:
          isDark ? cs.surfaceContainerHigh : cs.surfaceContainerLowest,
      borderColor: cs.outlineVariant,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BD Address Picker',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          PopupMenuButton<DemoThemePreset>(
            tooltip: 'Switch Theme',
            icon: const Icon(Icons.palette_outlined),
            initialValue: widget.preset,
            onSelected: widget.onPresetChanged,
            itemBuilder: (_) => DemoThemePreset.values
                .map(
                  (p) => PopupMenuItem(
                    value: p,
                    child: Row(
                      children: [
                        CircleAvatar(radius: 7, backgroundColor: p.seedColor),
                        const SizedBox(width: 10),
                        Text(p.label),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          IconButton(
            tooltip: 'Clear Address',
            onPressed: () {
              _controller.clear();
              setState(() {});
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Configuration Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.42),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.tune_rounded, size: 18, color: cs.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Customization',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<BdLanguage>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        segments: const [
                          ButtonSegment(
                            value: BdLanguage.english,
                            label: Text('English', maxLines: 1),
                          ),
                          ButtonSegment(
                            value: BdLanguage.bangla,
                            label: Text('বাংলা', maxLines: 1),
                          ),
                          ButtonSegment(
                            value: BdLanguage.both,
                            label: Text('Both', maxLines: 1),
                          ),
                        ],
                        selected: {_language},
                        onSelectionChanged: (v) =>
                            setState(() => _language = v.first),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<BdPickerMode>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        segments: const [
                          ButtonSegment(
                            value: BdPickerMode.bottomSheet,
                            label: Text('Sheet', maxLines: 1),
                          ),
                          ButtonSegment(
                            value: BdPickerMode.dropdown,
                            label: Text('Dropdown', maxLines: 1),
                          ),
                          ButtonSegment(
                            value: BdPickerMode.dialog,
                            label: Text('Dialog', maxLines: 1),
                          ),
                        ],
                        selected: {_mode},
                        onSelectionChanged: (v) =>
                            setState(() => _mode = v.first),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        FilterChip(
                          visualDensity: VisualDensity.compact,
                          labelPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          label: const Text('Quick Search'),
                          selected: _showQuickSearch,
                          onSelected: (v) =>
                              setState(() => _showQuickSearch = v),
                        ),
                        FilterChip(
                          visualDensity: VisualDensity.compact,
                          labelPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          label: const Text('Postcode'),
                          selected: _showPostalCode,
                          onSelected: (v) =>
                              setState(() => _showPostalCode = v),
                        ),
                        FilterChip(
                          visualDensity: VisualDensity.compact,
                          labelPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          label: const Text('Street'),
                          selected: _showStreet,
                          onSelected: (v) => setState(() => _showStreet = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Quick Presets
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text(
                      'Presets: ',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    ActionChip(
                      avatar: const Icon(Icons.bolt, size: 16),
                      label: const Text('Dhanmondi 1209'),
                      onPressed: () => _applyQuickPreset('1209'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.bolt, size: 16),
                      label: const Text('Chattogram'),
                      onPressed: () => _applyQuickPreset('4000'),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.bolt, size: 16),
                      label: const Text('Sylhet'),
                      onPressed: () => _applyQuickPreset('3100'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Main Address Picker FormField
              BdAddressFormField(
                controller: _controller,
                language: _language,
                mode: _mode,
                theme: pickerTheme,
                showQuickSearch: _showQuickSearch,
                showPostalCode: _showPostalCode,
                showStreetAddress: _showStreet,
                onChanged: (_) => setState(() {}),
                validator: (addr) {
                  if (addr == null || !addr.isComplete) {
                    return _language == BdLanguage.bangla
                        ? 'অনুগ্রহ করে বিভাগ, জেলা ও উপজেলা নির্বাচন করুন'
                        : 'Please select Division, District, and Upazila';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _controller.value
                              .formattedAddress(language: _language),
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Validate & Confirm Address'),
              ),
              const SizedBox(height: 16),

              // Live Output Preview
              ValueListenableBuilder<BdAddress>(
                valueListenable: _controller,
                builder: (context, address, _) {
                  if (address.isEmpty) return const SizedBox.shrink();
                  final lat =
                      address.upazila?.latitude ?? address.district?.latitude;
                  final lng =
                      address.upazila?.longitude ?? address.district?.longitude;

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: cs.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on_rounded,
                                size: 18, color: cs.primary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Formatted Output',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  setState(() => _showJson = !_showJson),
                              icon: Icon(
                                _showJson
                                    ? Icons.code_off
                                    : Icons.data_object,
                                size: 16,
                              ),
                              label: Text(_showJson ? 'Hide JSON' : 'JSON'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          address.formattedAddress(language: _language),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (lat != null && lng != null && lat != 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Coordinates: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                        if (_showJson) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cs.surface,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: SelectableText(
                              const JsonEncoder.withIndent('  ')
                                  .convert(address.toJson()),
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

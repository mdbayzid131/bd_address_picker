// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/bd_address.dart';
import '../models/bd_language.dart';
import '../services/bd_address_service.dart';
import 'bd_address_theme.dart';

/// Displays a searchable list of [items] in either a bottom sheet or dialog.
Future<T?> showBdSearchablePicker<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required String Function(T item) labelBuilder,
  required bool Function(T item, String query) filterBuilder,
  required BdPickerMode mode,
  required BdLanguage language,
  required BdAddressTheme theme,
  T? selectedItem,
  String Function(T item)? subtitleBuilder,
}) {
  Widget contentBuilder(BuildContext ctx) => _SearchableListModal<T>(
        title: title,
        items: items,
        selectedItem: selectedItem,
        labelBuilder: labelBuilder,
        subtitleBuilder: subtitleBuilder,
        filterBuilder: filterBuilder,
        language: language,
        theme: theme,
      );

  if (mode == BdPickerMode.dialog) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor:
            theme.backgroundColor ?? Theme.of(ctx).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.borderRadius),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 560),
          child: contentBuilder(ctx),
        ),
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor:
        theme.backgroundColor ?? Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(theme.borderRadius + 4),
      ),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, _) => contentBuilder(ctx),
    ),
  );
}

/// Displays a unified quick-search modal across all divisions, districts,
/// upazilas, and postal codes.
Future<BdAddressSearchResult?> showBdQuickSearchModal({
  required BuildContext context,
  required BdLanguage language,
  required BdAddressTheme theme,
}) {
  return showModalBottomSheet<BdAddressSearchResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor:
        theme.backgroundColor ?? Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(theme.borderRadius + 4),
      ),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (_, _) => _QuickSearchModal(
        language: language,
        theme: theme,
      ),
    ),
  );
}

class _SearchableListModal<T> extends StatefulWidget {
  const _SearchableListModal({
    required this.title,
    required this.items,
    required this.labelBuilder,
    required this.filterBuilder,
    required this.language,
    required this.theme,
    this.selectedItem,
    this.subtitleBuilder,
  });

  final String title;
  final List<T> items;
  final T? selectedItem;
  final String Function(T item) labelBuilder;
  final String Function(T item)? subtitleBuilder;
  final bool Function(T item, String query) filterBuilder;
  final BdLanguage language;
  final BdAddressTheme theme;

  @override
  State<_SearchableListModal<T>> createState() =>
      _SearchableListModalState<T>();
}

class _SearchableListModalState<T> extends State<_SearchableListModal<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final primary = widget.theme.primaryColor ?? cs.primary;
    final filtered = _query.trim().isEmpty
        ? widget.items
        : widget.items
            .where((item) => widget.filterBuilder(item, _query))
            .toList(growable: false);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: widget.theme.textColor,
                      ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            autofocus: false,
            onChanged: (val) => setState(() => _query = val),
            decoration: InputDecoration(
              hintText: widget.theme.resolveSearchHint(widget.language),
              prefixIcon: Icon(Icons.search, color: primary),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.theme.borderRadius),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    widget.theme.resolveNoResultsText(widget.language),
                    style: TextStyle(
                      color: widget.theme.hintColor ?? cs.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, index) {
                    final item = filtered[index];
                    final isSelected = item == widget.selectedItem;
                    final subtitle = widget.subtitleBuilder?.call(item);

                    return ListTile(
                      selected: isSelected,
                      selectedColor: primary,
                      title: Text(
                        widget.labelBuilder(item),
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      subtitle: subtitle != null ? Text(subtitle) : null,
                      trailing: isSelected
                          ? Icon(Icons.check_circle, color: primary)
                          : null,
                      onTap: () => Navigator.of(context).pop(item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _QuickSearchModal extends StatefulWidget {
  const _QuickSearchModal({
    required this.language,
    required this.theme,
  });

  final BdLanguage language;
  final BdAddressTheme theme;

  @override
  State<_QuickSearchModal> createState() => _QuickSearchModalState();
}

class _QuickSearchModalState extends State<_QuickSearchModal> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final primary = widget.theme.primaryColor ?? cs.primary;
    final results = _query.trim().isEmpty
        ? const <BdAddressSearchResult>[]
        : BdAddressService.search(_query, limit: 35);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
          child: Row(
            children: [
              Icon(Icons.travel_explore, color: primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.language == BdLanguage.bangla
                      ? 'দ্রুত ঠিকানা খুঁজুন'
                      : 'Quick Address Search',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            autofocus: true,
            onChanged: (val) => setState(() => _query = val),
            decoration: InputDecoration(
              hintText: widget.theme.resolveQuickSearchHint(widget.language),
              prefixIcon: Icon(Icons.search, color: primary),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.theme.borderRadius),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _query.trim().isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      widget.language == BdLanguage.bangla
                          ? 'যেমন: সাভার, ধানমন্ডি, চট্টগ্রাম, 1209'
                          : 'Try: Savar, Dhanmondi, Chittagong, 1209',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: widget.theme.hintColor ?? cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : results.isEmpty
                  ? Center(
                      child: Text(
                        widget.theme.resolveNoResultsText(widget.language),
                        style: TextStyle(
                          color: widget.theme.hintColor ?? cs.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (ctx, index) {
                        final hit = results[index];
                        final code = hit.postalCode == null
                            ? null
                            : widget.language == BdLanguage.bangla
                                ? BdAddress.toBanglaDigits(hit.postalCode!.code)
                                : hit.postalCode!.code;
                        final title = hit.postalCode != null
                            ? '${hit.postalCode!.displaySubOffice(widget.language)} ($code)'
                            : (hit.upazila?.displayName(widget.language) ??
                                hit.district?.displayName(widget.language) ??
                                hit.division.displayName(widget.language));
                        return ListTile(
                          leading: Icon(Icons.location_on_outlined,
                              color: primary),
                          title: Text(title),
                          subtitle: Text(hit.displayPath(widget.language)),
                          onTap: () => Navigator.of(context).pop(hit),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

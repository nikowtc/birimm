import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/app_preferences.dart';
import '../models/currency.dart';
import '../models/currency_names.dart';
import '../theme/app_theme.dart';
import '../utils/asset_search.dart';
import 'motion.dart';

Future<Currency?> showCurrencyPicker(
  BuildContext context, {
  required List<Currency> currencies,
  required Currency selected,
  required String title,
  List<String> favoriteCodes = const [],
  Future<bool> Function(Currency currency)? onFavoriteToggle,
}) {
  return showSmoothDialog<Currency>(
    context: context,
    builder: (context) => CurrencyPickerDialog(
      currencies: currencies,
      selected: selected,
      title: title,
      favoriteCodes: favoriteCodes,
      onFavoriteToggle: onFavoriteToggle,
    ),
  );
}

class CurrencyPickerDialog extends StatefulWidget {
  const CurrencyPickerDialog({
    super.key,
    required this.currencies,
    required this.selected,
    required this.title,
    this.favoriteCodes = const [],
    this.onFavoriteToggle,
  });

  final List<Currency> currencies;
  final Currency selected;
  final String title;
  final List<String> favoriteCodes;
  final Future<bool> Function(Currency currency)? onFavoriteToggle;

  @override
  State<CurrencyPickerDialog> createState() => _CurrencyPickerDialogState();
}

class _CurrencyPickerDialogState extends State<CurrencyPickerDialog> {
  final TextEditingController _searchController = TextEditingController();
  late final Set<String> _favoriteCodes = {
    for (final code in widget.favoriteCodes) code.toUpperCase(),
  };
  String _query = '';
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Currency> _matches(CurrencyKind kind) {
    final base = widget.currencies
        .where((currency) => currency.kind == kind)
        .where(
          (currency) =>
              !_favoritesOnly ||
              _favoriteCodes.contains(currency.code.toUpperCase()),
        )
        .toList(growable: false);
    return searchCurrencies(
      base,
      _query,
      languageCode: context.l10n.language.languageCode,
    );
  }

  Future<void> _toggleFavorite(Currency currency) async {
    final callback = widget.onFavoriteToggle;
    if (callback == null) return;
    final isFavorite = await callback(currency);
    if (!mounted) return;
    setState(() {
      final code = currency.code.toUpperCase();
      if (isFavorite) {
        _favoriteCodes.add(code);
      } else {
        _favoriteCodes.remove(code);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final width = math.min(480.0, size.width - 32);
    final height = math.min(
      620.0,
      math.max(260.0, size.height - keyboardInset - 48),
    );
    final fiat = _matches(CurrencyKind.fiat);
    final crypto = _matches(CurrencyKind.crypto);
    final metals = _matches(CurrencyKind.metal);
    final languageCode = l10n.language.languageCode;
    final hasResults =
        fiat.isNotEmpty || crypto.isNotEmpty || metals.isNotEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.border),
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('currency-search-field'),
                      controller: _searchController,
                      autofocus: true,
                      onChanged: (value) => setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.searchCurrenciesHint,
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: l10n.clearSearch,
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                              ),
                      ),
                    ),
                  ),
                  if (widget.onFavoriteToggle != null) ...[
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.fast),
                      curve: AppMotion.curve,
                      decoration: BoxDecoration(
                        color: _favoritesOnly
                            ? colors.accentSoft
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _favoritesOnly
                              ? colors.accent.withValues(alpha: 0.35)
                              : Colors.transparent,
                        ),
                      ),
                      child: IconButton(
                        key: const Key('favorites-filter-button'),
                        tooltip: _favoritesOnly
                            ? l10n.favoritesTitle
                            : l10n.addToFavorites,
                        isSelected: _favoritesOnly,
                        onPressed: () =>
                            setState(() => _favoritesOnly = !_favoritesOnly),
                        icon: AnimatedStarIcon(
                          favorite: _favoritesOnly,
                          activeColor: colors.warning,
                          inactiveColor: colors.textMuted,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Divider(height: 1, color: colors.border),
            Expanded(
              child: AnimatedStateSwitcher(
                duration: AppMotion.fast,
                alignment: Alignment.center,
                child: !hasResults
                    ? _EmptySearch(
                        key: const ValueKey('picker-empty'),
                        query: _query,
                        favoritesOnly: _favoritesOnly,
                      )
                    : ListView(
                        key: ValueKey('picker-list-$_favoritesOnly'),
                        primary: false,
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                        children: [
                          if (metals.isNotEmpty) ...[
                            _GroupLabel(l10n.quickMetals),
                            for (final currency in metals)
                              _CurrencyRow(
                                currency: currency,
                                selected: currency == widget.selected,
                                favorite: _favoriteCodes.contains(
                                  currency.code,
                                ),
                                showFavorite: widget.onFavoriteToggle != null,
                                onFavorite: () => _toggleFavorite(currency),
                                onTap: () =>
                                    Navigator.of(context).pop(currency),
                                languageCode: languageCode,
                              ),
                          ],
                          if (fiat.isNotEmpty) ...[
                            _GroupLabel(l10n.fiatCurrencies),
                            for (final currency in fiat)
                              _CurrencyRow(
                                currency: currency,
                                selected: currency == widget.selected,
                                favorite: _favoriteCodes.contains(
                                  currency.code,
                                ),
                                showFavorite: widget.onFavoriteToggle != null,
                                onFavorite: () => _toggleFavorite(currency),
                                onTap: () =>
                                    Navigator.of(context).pop(currency),
                                languageCode: languageCode,
                              ),
                          ],
                          if (crypto.isNotEmpty) ...[
                            _GroupLabel(l10n.cryptoAssets),
                            for (final currency in crypto)
                              _CurrencyRow(
                                currency: currency,
                                selected: currency == widget.selected,
                                favorite: _favoriteCodes.contains(
                                  currency.code,
                                ),
                                showFavorite: widget.onFavoriteToggle != null,
                                onFavorite: () => _toggleFavorite(currency),
                                onTap: () =>
                                    Navigator.of(context).pop(currency),
                                languageCode: languageCode,
                              ),
                          ],
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 6),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: context.colors.textMuted, letterSpacing: 1.2),
      ),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.currency,
    required this.selected,
    required this.favorite,
    required this.showFavorite,
    required this.onFavorite,
    required this.onTap,
    required this.languageCode,
  });

  final Currency currency;
  final bool selected;
  final bool favorite;
  final bool showFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final displayName = CurrencyNames.displayName(currency, languageCode);
    final duration = AppMotion.of(context, AppMotion.fast);

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: InteractiveSurface(
        inkKey: Key('currency-option-${currency.code}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        color: selected ? colors.accentSoft : Colors.transparent,
        hoverColor: selected
            ? colors.accentSoft
            : colors.surfaceMuted.withValues(alpha: 0.8),
        pressScale: 0.985,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: currency.isFiat
                    ? colors.surfaceRaised
                    : currency.isMetal
                    ? colors.accentSoft
                    : colors.warningSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                currency.symbol,
                maxLines: 1,
                style: TextStyle(
                  color: currency.isFiat
                      ? colors.textPrimary
                      : currency.isMetal
                      ? colors.accentStrong
                      : colors.warning,
                  fontSize: currency.symbol.length > 2 ? 10 : 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        currency.code,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        currency.isMetal
                            ? l10n.quickMetals
                            : currency.isCrypto
                            ? l10n.crypto
                            : l10n.fiat,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: currency.isMetal
                              ? colors.accentStrong
                              : currency.isCrypto
                              ? colors.warning
                              : colors.textMuted,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            if (showFavorite)
              IconButton(
                key: Key('favorite-currency-${currency.code}'),
                tooltip: favorite
                    ? l10n.removeFromFavorites
                    : l10n.addToFavorites,
                visualDensity: VisualDensity.compact,
                onPressed: onFavorite,
                icon: AnimatedStarIcon(
                  favorite: favorite,
                  activeColor: colors.warning,
                  inactiveColor: colors.textMuted,
                  size: 19,
                ),
              ),
            AnimatedSwitcher(
              duration: duration,
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: selected
                  ? Icon(
                      Icons.check_circle_rounded,
                      key: const ValueKey('selected'),
                      size: 19,
                      color: colors.accent,
                    )
                  : const SizedBox(
                      key: ValueKey('unselected'),
                      width: 19,
                      height: 19,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({
    super.key,
    required this.query,
    required this.favoritesOnly,
  });

  final String query;
  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, color: colors.textMuted, size: 30),
            const SizedBox(height: 10),
            Text(
              favoritesOnly && query.trim().isEmpty
                  ? l10n.noFavoriteCurrencies
                  : l10n.noCurrencyMatches(query),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

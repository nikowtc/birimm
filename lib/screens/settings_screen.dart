import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_info.dart';
import '../l10n/app_localizations.dart';
import '../models/app_preferences.dart';
import '../models/rate_status.dart';
import '../providers/asset_quotes_controller.dart';
import '../providers/calculator_controller.dart';
import '../providers/markets_controller.dart';
import '../theme/app_theme.dart';
import '../utils/error_messages.dart';
import '../utils/external_links.dart';
import '../utils/formatting.dart';
import '../widgets/brand_mark.dart';
import '../widgets/currency_picker_dialog.dart';
import '../widgets/motion.dart';
import '../widgets/panel.dart';

/// Appearance, language, output currency, data transparency, and attribution.
///
/// This is a full destination rather than a dialog so the controls never fight
/// the calculator for space on compact screens.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _refreshing = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickOutputCurrency(CalculatorController controller) async {
    final selected = await showCurrencyPicker(
      context,
      currencies: controller.currencies,
      selected: controller.outputCurrency,
      title: context.l10n.selectOutputCurrency,
      favoriteCodes: [
        for (final currency in controller.favoriteCurrencies) currency.code,
      ],
      onFavoriteToggle: controller.toggleCurrencyFavorite,
    );
    if (!mounted || selected == null) return;
    controller.setOutputCurrency(selected);
  }

  Future<void> _refreshAll() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    final calculator = context.read<CalculatorController>();
    try {
      await calculator.refreshAllData();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final calculator = context.watch<CalculatorController>();
    final markets = context.watch<MarketsController>();
    final assets = context.watch<AssetQuotesController>();
    final l10n = context.l10n;
    final colors = context.colors;
    final horizontalPadding = MediaQuery.sizeOf(context).width >= 760
        ? 30.0
        : 16.0;
    final busy =
        _refreshing ||
        calculator.isLoadingRates ||
        markets.isLoading ||
        assets.isLoading;

    return SingleChildScrollView(
      key: const Key('settings-page'),
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        24,
        horizontalPadding,
        32,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                eyebrow: l10n.appName,
                title: l10n.settingsTitle,
                trailing: IconButton(
                  key: const Key('settings-refresh-button'),
                  tooltip: busy ? l10n.updating : l10n.refreshAll,
                  onPressed: busy ? null : _refreshAll,
                  icon: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.fast),
                    child: busy
                        ? SizedBox(
                            key: const ValueKey('busy'),
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.8,
                              color: colors.accent,
                            ),
                          )
                        : const Icon(
                            Icons.refresh_rounded,
                            key: ValueKey('idle'),
                            size: 20,
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedBannerSlot(
                visible: calculator.persistenceError != null,
                padding: const EdgeInsets.only(bottom: 12),
                child: calculator.persistenceError == null
                    ? const SizedBox.shrink()
                    : NoticeBanner(
                        icon: Icons.save_outlined,
                        tone: NoticeTone.warning,
                        message: localizePersistenceMessage(
                          l10n,
                          calculator.persistenceError!,
                        ),
                      ),
              ),
              AnimatedBannerSlot(
                visible: calculator.rateRefreshError != null,
                padding: const EdgeInsets.only(bottom: 12),
                child: calculator.rateRefreshError == null
                    ? const SizedBox.shrink()
                    : NoticeBanner(
                        icon: Icons.error_outline_rounded,
                        tone: NoticeTone.danger,
                        message: l10n.ratesUpdateError,
                        detail: calculator.rateRefreshError,
                      ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 820;
                  final preferencesColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PreferencesPanel(
                        calculator: calculator,
                        onPickOutput: () => _pickOutputCurrency(calculator),
                      ),
                      const SizedBox(height: 16),
                      _StoragePanel(calculator: calculator),
                    ],
                  );
                  final dataColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DataPanel(
                        calculator: calculator,
                        markets: markets,
                        assets: assets,
                        busy: busy,
                        onRefresh: _refreshAll,
                      ),
                      const SizedBox(height: 16),
                      const _AboutPanel(),
                    ],
                  );
                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        preferencesColumn,
                        const SizedBox(height: 16),
                        dataColumn,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: preferencesColumn),
                      const SizedBox(width: 16),
                      Expanded(child: dataColumn),
                    ],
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

class _PreferencesPanel extends StatelessWidget {
  const _PreferencesPanel({
    required this.calculator,
    required this.onPickOutput,
  });

  final CalculatorController calculator;
  final VoidCallback onPickOutput;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final themeLabels = <AppThemePreference, String>{
      AppThemePreference.dark: l10n.themeDark,
      AppThemePreference.light: l10n.themeLight,
      AppThemePreference.system: l10n.themeSystem,
    };
    return _SettingsPanel(
      title: l10n.preferencesTitle,
      children: [
        _SettingBlock(
          title: l10n.appearance,
          child: Align(
            alignment: Alignment.centerLeft,
            child: SegmentedControl<AppThemePreference>(
              key: const Key('settings-theme-control'),
              values: AppThemePreference.values,
              labels: [
                for (final preference in AppThemePreference.values)
                  themeLabels[preference]!,
              ],
              selected: calculator.theme,
              onChanged: calculator.setTheme,
            ),
          ),
        ),
        const _PanelDivider(),
        _SettingBlock(
          title: l10n.languageLabel,
          child: SegmentedControl<AppLanguage>(
            key: const Key('settings-language-control'),
            values: AppLanguage.values,
            labels: [
              for (final language in AppLanguage.values) language.nativeName,
            ],
            selected: calculator.language,
            onChanged: calculator.setLanguage,
          ),
        ),
        const _PanelDivider(),
        _SettingBlock(
          title: l10n.outputCurrency,
          child: Align(
            alignment: Alignment.centerLeft,
            child: InteractiveSurface(
              inkKey: const Key('settings-output-currency'),
              onTap: onPickOutput,
              borderRadius: BorderRadius.circular(11),
              color: colors.surfaceMuted,
              hoverColor: colors.surfaceRaised,
              borderColor: colors.borderStrong,
              hoverBorderColor: colors.accent.withValues(alpha: 0.5),
              pressScale: 0.96,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.fast),
                child: Row(
                  key: ValueKey(calculator.outputCurrency.code),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      calculator.outputCurrency.symbol,
                      style: TextStyle(
                        color: calculator.outputCurrency.isCrypto
                            ? colors.warning
                            : colors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      calculator.outputCurrency.code,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.unfold_more_rounded,
                      size: 15,
                      color: colors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DataPanel extends StatelessWidget {
  const _DataPanel({
    required this.calculator,
    required this.markets,
    required this.assets,
    required this.busy,
    required this.onRefresh,
  });

  final CalculatorController calculator;
  final MarketsController markets;
  final AssetQuotesController assets;
  final bool busy;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final localeName = l10n.localeName;
    final cryptoTimestamp =
        calculator.cryptoMarketStatus.updatedAt ?? calculator.ratesFetchedAt;

    return _SettingsPanel(
      title: l10n.ratesAndData,
      trailing: FilledButton.icon(
        key: const Key('settings-refresh-all'),
        onPressed: busy ? null : () => unawaited(onRefresh()),
        icon: AnimatedSwitcher(
          duration: AppMotion.of(context, AppMotion.fast),
          child: busy
              ? SizedBox(
                  key: const ValueKey('busy'),
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.onAccent,
                  ),
                )
              : const Icon(
                  Icons.refresh_rounded,
                  key: ValueKey('idle'),
                  size: 16,
                ),
        ),
        label: Text(busy ? l10n.updating : l10n.refreshAll),
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 38),
          padding: const EdgeInsets.symmetric(horizontal: 13),
          textStyle: const TextStyle(fontSize: 12.5),
        ),
      ),
      children: [
        _SourceRow(
          label: l10n.fiatRates,
          source: 'ExchangeRate-API',
          status: calculator.fiatStatus,
          timestamp: calculator.fiatStatus.updatedAt,
          localeName: localeName,
        ),
        const SizedBox(height: 9),
        _SourceRow(
          label: l10n.cryptoPrices,
          source: 'CoinGecko',
          status: calculator.cryptoMarketStatus,
          timestamp: cryptoTimestamp,
          localeName: localeName,
        ),
        const SizedBox(height: 9),
        _SourceRow(
          label: l10n.quickMetals,
          source: 'Gold-API / Currency-API',
          status: assets.metalStatus,
          timestamp: assets.metalStatus.updatedAt,
          localeName: localeName,
        ),
        const SizedBox(height: 9),
        _SourceRow(
          label: l10n.marketOverview,
          source: l10n.assetsLoaded(markets.loadedQuoteCount),
          status: markets.status,
          timestamp: markets.fetchedAt,
          localeName: localeName,
          detail: markets.isUsingCachedData && markets.errorMessage != null
              ? l10n.marketRefreshError
              : null,
        ),
        AnimatedBannerSlot(
          visible: markets.errorMessage != null && markets.quotes.isEmpty,
          padding: const EdgeInsets.only(top: 10),
          child: NoticeBanner(
            icon: Icons.error_outline_rounded,
            tone: NoticeTone.danger,
            message: l10n.marketUnavailableTitle,
            detail: markets.errorMessage,
          ),
        ),
      ],
    );
  }
}

class _StoragePanel extends StatelessWidget {
  const _StoragePanel({required this.calculator});

  final CalculatorController calculator;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SettingsPanel(
      title: l10n.storage,
      children: [
        _FactLine(
          icon: Icons.star_outline_rounded,
          label: l10n.favoritesTitle,
          value: l10n.favoritesSaved(calculator.favoriteCurrencies.length),
        ),
        const SizedBox(height: 9),
        _FactLine(
          icon: Icons.history_rounded,
          label: l10n.historyTitle,
          value: l10n.historySaved(calculator.history.length),
        ),
      ],
    );
  }
}

class _AboutPanel extends StatefulWidget {
  const _AboutPanel();

  @override
  State<_AboutPanel> createState() => _AboutPanelState();
}

class _AboutPanelState extends State<_AboutPanel> {
  bool _sourcesExpanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return _SettingsPanel(
      title: l10n.about,
      children: [
        Align(alignment: Alignment.centerLeft, child: BrandLogo(width: 148)),
        const SizedBox(height: 16),
        _FactLine(
          icon: Icons.person_rounded,
          label: l10n.developedBy,
          value: AppInfo.developer,
        ),
        const SizedBox(height: 7),
        _FactLine(
          icon: Icons.tag_rounded,
          label: '${l10n.versionLabelShort} · ${l10n.buildLabel}',
          value: '${AppInfo.version} +${AppInfo.buildNumber}',
        ),
        const _PanelDivider(),
        SectionLabel(l10n.website),
        const SizedBox(height: 6),
        _AttributionLink(label: AppInfo.websiteUrl, url: AppInfo.websiteUrl),
        const SizedBox(height: 10),
        SectionLabel(l10n.repository),
        const SizedBox(height: 6),
        _AttributionLink(
          label: AppInfo.repositoryUrl,
          url: AppInfo.repositoryUrl,
        ),
        const _PanelDivider(),
        InteractiveSurface(
          onTap: () => setState(() => _sourcesExpanded = !_sourcesExpanded),
          borderRadius: BorderRadius.circular(7),
          hoverColor: colors.surfaceMuted,
          pressScale: 0.99,
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Row(
            children: [
              Expanded(child: SectionLabel(l10n.dataSources)),
              AnimatedRotation(
                turns: _sourcesExpanded ? 0.5 : 0.0,
                duration: AppMotion.of(context, AppMotion.fast),
                curve: AppMotion.curve,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: AppMotion.of(context, AppMotion.normal),
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: _sourcesExpanded
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    _AttributionLink(
                      label: '${l10n.fiatDataBy} ExchangeRate-API',
                      url: exchangeRateApiUrl,
                    ),
                    const SizedBox(height: 6),
                    _AttributionLink(
                      label: '${l10n.cryptoDataBy} CoinGecko',
                      url: coinGeckoUrl,
                    ),
                    const SizedBox(height: 6),
                    _AttributionLink(
                      label: '${l10n.quickMetals}: Gold-API',
                      url: goldApiUrl,
                    ),
                    const SizedBox(height: 6),
                    _AttributionLink(
                      label: l10n.marketDataByYahoo,
                      url: yahooFinanceUrl,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.dataDescription,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        const _PanelDivider(),
        SectionLabel(l10n.privacy),
        const SizedBox(height: 6),
        Text(
          l10n.privacyBody,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textSecondary, height: 1.45),
        ),
      ],
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 13, 13, 12),
            child: Row(
              children: [
                Expanded(child: SectionLabel(title)),
                ?trailing,
              ],
            ),
          ),
          Divider(height: 1, color: context.colors.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 14, 17, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingBlock extends StatelessWidget {
  const _SettingBlock({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _SourceRow extends StatefulWidget {
  const _SourceRow({
    required this.label,
    required this.source,
    required this.status,
    required this.timestamp,
    required this.localeName,
    this.detail,
  });

  final String label;
  final String source;
  final RateOriginInfo status;
  final DateTime? timestamp;
  final String localeName;
  final String? detail;

  @override
  State<_SourceRow> createState() => _SourceRowState();
}

class _SourceRowState extends State<_SourceRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final status = widget.status;
    final color = status.isLive
        ? colors.positive
        : status.isCached
        ? colors.warning
        : colors.danger;
    final state = status.isLive
        ? l10n.live
        : status.isCached
        ? l10n.cached
        : l10n.unavailable;

    return InteractiveSurface(
      onTap: () => setState(() => _expanded = !_expanded),
      borderRadius: BorderRadius.circular(10),
      color: colors.surfaceMuted,
      hoverColor: colors.surfaceRaised.withValues(alpha: 0.72),
      borderColor: colors.border,
      hoverBorderColor: colors.borderStrong,
      pressScale: 0.99,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusDot(color: color, size: 6),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  widget.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SoftChip(
                label: state,
                color: color,
                background: status.isLive
                    ? colors.positiveSoft
                    : status.isCached
                    ? colors.warningSoft
                    : colors.dangerSoft,
                icon: status.isLive
                    ? Icons.sensors_rounded
                    : status.isCached
                    ? Icons.cloud_off_rounded
                    : Icons.remove_circle_outline_rounded,
              ),
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: _expanded ? 0.5 : 0.0,
                duration: AppMotion.of(context, AppMotion.fast),
                curve: AppMotion.curve,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.textMuted, fontSize: 10.5),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.timestamp == null
                      ? l10n.noRateSnapshot
                      : formatTimestamp(
                          widget.timestamp,
                          localeName: widget.localeName,
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.textMuted, fontSize: 10.5),
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: AppMotion.of(context, AppMotion.normal),
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Divider(height: 1, color: colors.border),
                        const SizedBox(height: 7),
                        Text(
                          widget.timestamp == null
                              ? l10n.noRateSnapshot
                              : '${l10n.updated}: ${formatFullTimestamp(widget.timestamp, localeName: widget.localeName)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.textSecondary,
                                fontSize: 10.5,
                              ),
                        ),
                        if (status.errorMessage != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            status.errorMessage!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: colors.danger,
                                  fontSize: 10.5,
                                ),
                          ),
                        ],
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          if (widget.detail case final detail?) ...[
            const SizedBox(height: 5),
            Text(
              detail,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.warning, fontSize: 10.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _FactLine extends StatelessWidget {
  const _FactLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(icon, size: 15, color: colors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.textSecondary),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _AttributionLink extends StatefulWidget {
  const _AttributionLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  State<_AttributionLink> createState() => _AttributionLinkState();
}

class _AttributionLinkState extends State<_AttributionLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduced = AppMotion.isReduced(context);
    final duration = AppMotion.of(context, AppMotion.fast);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: InkWell(
        key: Key('settings-link-${widget.url}'),
        borderRadius: BorderRadius.circular(6),
        onTap: () => openExternalLink(context, widget.url),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
          child: Row(
            children: [
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: AppMotion.curve,
                  style:
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _hovered
                            ? colors.textPrimary
                            : colors.textSecondary,
                        fontSize: 11.5,
                        decoration: TextDecoration.underline,
                        decorationColor: _hovered
                            ? colors.accent
                            : colors.textMuted.withValues(alpha: 0.5),
                      ) ??
                      TextStyle(color: colors.textSecondary),
                  child: Text(widget.label),
                ),
              ),
              const SizedBox(width: 4),
              AnimatedSlide(
                offset: _hovered && !reduced
                    ? const Offset(0.14, -0.08)
                    : Offset.zero,
                duration: duration,
                curve: AppMotion.curve,
                child: Icon(
                  Icons.open_in_new_rounded,
                  size: 12,
                  color: _hovered ? colors.accent : colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PanelDivider extends StatelessWidget {
  const _PanelDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Divider(height: 1, color: context.colors.border),
    );
  }
}

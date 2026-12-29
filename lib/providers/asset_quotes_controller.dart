// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../models/listed_asset.dart';
import '../models/rate_status.dart';
import '../services/app_storage.dart';
import '../services/asset_quote_service.dart';

/// State for stocks, indices, and precious metals.
///
/// Quotes are fetched in small concurrent batches, cached for offline use, and
/// never replaced by placeholder values. A partial refresh keeps older quotes
/// for the failed symbols and reports the overall state as cached.
class AssetQuotesController extends ChangeNotifier {
  AssetQuotesController({
    required AssetQuoteService service,
    required AppStorage storage,
    this.autoRefreshInterval,
    DateTime Function()? clock,
    this.assets = AssetCatalog.all,
  }) : _service = service,
       _storage = storage,
       _clock = clock ?? DateTime.now;

  static const Duration staleAfter = Duration(minutes: 15);
  static const int batchSize = 4;

  final AssetQuoteService _service;
  final AppStorage _storage;
  final DateTime Function() _clock;
  final List<ListedAsset> assets;
  final Duration? autoRefreshInterval;

  Timer? _autoRefreshTimer;
  bool _disposed = false;
  bool _initialized = false;
  bool _isLoading = false;
  AssetQuoteSnapshot? _snapshot;
  RateOriginInfo _status = const RateOriginInfo.unavailable();
  String? _errorMessage;

  bool get isInitialized => _initialized;
  bool get isLoading => _isLoading;
  AssetQuoteSnapshot? get snapshot => _snapshot;
  List<AssetQuote> get quotes => _snapshot?.quotes ?? const [];
  RateOriginInfo get status => _status;
  String? get errorMessage => _errorMessage;
  bool get hasQuotes => quotes.isNotEmpty;
  bool get isUsingCachedData => _status.isCached;
  DateTime? get fetchedAt => _snapshot?.fetchedAt;

  /// Status specifically for precious-metal quotes (XAU, XAG), independent of
  /// any non-metal symbols that may fail due to browser CORS or rate limits.
  RateOriginInfo get metalStatus {
    final metalQuotes = quotesOfKind(ListedAssetKind.metal);
    if (metalQuotes.isEmpty) {
      return RateOriginInfo.unavailable(errorMessage: _errorMessage);
    }
    final expectedMetals = assets
        .where((asset) => asset.isMetal)
        .map((asset) => asset.symbol)
        .toSet();
    final failedMetals = (_snapshot?.failedSymbols ?? const <String>[])
        .where(expectedMetals.contains)
        .toList();
    DateTime? latest;
    for (final quote in metalQuotes) {
      final candidate = quote.marketTime ?? quote.fetchedAt;
      if (latest == null || candidate.isAfter(latest)) latest = candidate;
    }
    final updatedAt = latest ?? _snapshot?.fetchedAt;
    if (_status.isLive && failedMetals.isEmpty) {
      return RateOriginInfo(origin: RateOrigin.live, updatedAt: updatedAt);
    }
    if (failedMetals.isEmpty &&
        !_status.isUnavailable &&
        _snapshot != null &&
        metalQuotes.length >= expectedMetals.length) {
      return RateOriginInfo(
        origin: _status.origin,
        updatedAt: updatedAt,
        errorMessage: _status.isCached ? _errorMessage : null,
      );
    }
    return RateOriginInfo(
      origin: RateOrigin.cached,
      updatedAt: updatedAt,
      errorMessage: _errorMessage,
    );
  }

  AssetQuote? quoteFor(String code) {
    final normalized = code.trim().toUpperCase();
    for (final quote in quotes) {
      if (quote.code == normalized) return quote;
    }
    return null;
  }

  List<AssetQuote> quotesOfKind(ListedAssetKind kind) =>
      quotes.where((quote) => quote.asset.kind == kind).toList(growable: false);

  /// Units of metal per 1 USD, used by Quick Conversion through the same USD
  /// reference as every currency.
  Map<String, double> get metalUnitsPerUsd {
    final result = <String, double>{};
    for (final quote in quotes) {
      if (!quote.asset.isMetal) continue;
      final perGram = quote.usdPerGram;
      if (perGram == null || !perGram.isFinite || perGram <= 0) continue;
      final units = 1 / perGram;
      if (units.isFinite && units > 0) result[quote.code] = units;
    }
    return result;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final cached = await _storage.loadAssetQuotes();
      if (cached != null) {
        _snapshot = cached;
        _status = RateOriginInfo(
          origin: RateOrigin.cached,
          updatedAt: cached.fetchedAt,
        );
      }
    } catch (error, stackTrace) {
      developer.log(
        'Could not load cached asset quotes.',
        name: 'AssetQuotesController',
        error: error,
        stackTrace: stackTrace,
      );
    }
    _notify();
    _startAutoRefreshTimer();
  }

  Future<void> refreshIfStale({Duration maxAge = staleAfter}) async {
    final fetchedAt = _snapshot?.fetchedAt;
    if (fetchedAt != null) {
      final age = _clock().toUtc().difference(fetchedAt.toUtc());
      if (age < maxAge) return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();

    final fresh = <AssetQuote>[];
    final failed = <String>[];
    try {
      for (var start = 0; start < assets.length; start += batchSize) {
        final end = (start + batchSize).clamp(0, assets.length);
        final batch = assets.sublist(start, end);
        final results = await Future.wait([
          for (final asset in batch)
            _service
                .fetchQuote(asset)
                .then<AssetQuote?>(
                  (quote) => quote,
                  onError: (Object error, StackTrace stackTrace) {
                    developer.log(
                      'Asset quote failed for ${asset.symbol}.',
                      name: 'AssetQuotesController',
                      error: error,
                      stackTrace: stackTrace,
                    );
                    return null;
                  },
                ),
        ]);
        for (var index = 0; index < results.length; index++) {
          final quote = results[index];
          if (quote == null) {
            failed.add(batch[index].symbol);
          } else {
            fresh.add(quote);
          }
        }
      }

      final previous = _snapshot;
      final oldByCode = {
        for (final quote in previous?.quotes ?? const <AssetQuote>[])
          quote.code: quote,
      };
      final merged = <AssetQuote>[];
      for (final asset in assets) {
        final quote = fresh
            .where((item) => item.code == asset.symbol)
            .firstOrNull;
        if (quote != null) {
          merged.add(quote);
          continue;
        }
        final old = oldByCode[asset.symbol];
        if (old != null) merged.add(old);
      }

      if (merged.isEmpty) {
        _status = RateOriginInfo.unavailable(
          errorMessage: failed.isEmpty
              ? 'The asset provider returned no quotes.'
              : 'The asset provider could not be reached.',
        );
        _errorMessage = _status.errorMessage;
        return;
      }

      _snapshot = AssetQuoteSnapshot(
        quotes: List.unmodifiable(merged),
        fetchedAt: _clock().toUtc(),
        failedSymbols: List.unmodifiable(failed),
      );
      final allFresh = failed.isEmpty;
      _status = RateOriginInfo(
        origin: allFresh ? RateOrigin.live : RateOrigin.cached,
        updatedAt: _clock().toUtc(),
        errorMessage: allFresh
            ? null
            : 'Some asset quotes could not be refreshed.',
      );
      if (!allFresh) {
        _errorMessage = 'Some asset quotes could not be refreshed.';
      }
      await _persistSafely();
    } catch (error, stackTrace) {
      developer.log(
        'Asset refresh failed.',
        name: 'AssetQuotesController',
        error: error,
        stackTrace: stackTrace,
      );
      _errorMessage = 'Asset quotes could not be refreshed.';
      final previous = _snapshot;
      if (previous != null) {
        _status = RateOriginInfo(
          origin: RateOrigin.cached,
          updatedAt: previous.fetchedAt,
          errorMessage: _errorMessage,
        );
      } else {
        _status = RateOriginInfo.unavailable(errorMessage: _errorMessage);
      }
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> _persistSafely() async {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    try {
      await _storage.saveAssetQuotes(snapshot);
    } catch (error, stackTrace) {
      developer.log(
        'Could not persist asset quotes.',
        name: 'AssetQuotesController',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _startAutoRefreshTimer() {
    final interval = autoRefreshInterval;
    if (interval == null || interval <= Duration.zero) return;
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(interval, (_) {
      unawaited(refresh());
    });
  }

  void pauseAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
  }

  void resumeAutoRefresh() {
    _startAutoRefreshTimer();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _autoRefreshTimer?.cancel();
    super.dispose();
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

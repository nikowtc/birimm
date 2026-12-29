// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../models/currency.dart';
import '../models/market_data.dart';
import '../models/rate_status.dart';
import '../services/app_storage.dart';
import '../services/market_service.dart';

class MarketHistoryState {
  const MarketHistoryState({
    this.history,
    this.status = const RateOriginInfo.unavailable(),
    this.isLoading = false,
    this.errorMessage,
  });

  final PriceHistory? history;
  final RateOriginInfo status;
  final bool isLoading;
  final String? errorMessage;

  MarketHistoryState copyWith({
    PriceHistory? history,
    RateOriginInfo? status,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MarketHistoryState(
      history: history ?? this.history,
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

/// Independent state for the paged crypto market overview and chart cache.
class MarketsController extends ChangeNotifier {
  MarketsController({
    required MarketDataService service,
    required AppStorage storage,
    this.autoRefreshInterval,
    DateTime Function()? clock,
  }) : _service = service,
       _storage = storage,
       _clock = clock ?? DateTime.now;

  static const int pageSize = 100;
  static const int maxPages = 5;
  static const Duration historyTtl = Duration(minutes: 30);

  final MarketDataService _service;
  final AppStorage _storage;
  final DateTime Function() _clock;
  final Duration? autoRefreshInterval;

  Timer? _autoRefreshTimer;
  bool _disposed = false;
  bool _initialized = false;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  MarketSnapshot? _snapshot;
  RateOriginInfo _status = const RateOriginInfo.unavailable();
  String? _errorMessage;
  final Map<String, MarketHistoryState> _historyStates = {};
  final Map<String, Future<PriceHistory?>> _historyRequests = {};

  bool get isInitialized => _initialized;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  MarketSnapshot? get snapshot => _snapshot;
  List<MarketQuote> get quotes => _snapshot?.quotes ?? const [];
  RateOriginInfo get status => _status;
  String? get errorMessage => _errorMessage;
  bool get hasQuotes => quotes.isNotEmpty;
  bool get isUsingCachedData => _status.isCached;
  DateTime? get fetchedAt => _snapshot?.fetchedAt;
  bool get hasMore => _snapshot?.hasMore ?? true;
  int get loadedQuoteCount => quotes.length;

  MarketQuote? quoteFor(String code) {
    final normalized = code.toUpperCase();
    for (final quote in quotes) {
      if (quote.code == normalized) return quote;
    }
    return null;
  }

  Currency? currencyByCode(String code) => quoteFor(code)?.currency;

  MarketHistoryState historyState(Currency currency, PriceHistoryRange range) {
    return _historyStates[_key(currency.code, range)] ??
        const MarketHistoryState();
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final cached = await _storage.loadMarketCache();
      if (cached != null) {
        _snapshot = cached;
        _status = RateOriginInfo(
          origin: RateOrigin.cached,
          updatedAt: cached.providerUpdatedAt ?? cached.fetchedAt,
        );
      }
    } catch (error, stackTrace) {
      developer.log(
        'Could not load cached market data.',
        name: 'MarketsController',
        error: error,
        stackTrace: stackTrace,
      );
      _errorMessage = 'Cached market data could not be loaded.';
    }
    _notify();
    _startAutoRefreshTimer();
  }

  Future<void> refreshIfStale({
    Duration maxAge = const Duration(minutes: 5),
  }) async {
    final fetchedAt = _snapshot?.fetchedAt;
    if (fetchedAt != null) {
      final age = _clock().toUtc().difference(fetchedAt.toUtc());
      if (age < maxAge) return;
    }
    await refresh();
  }

  /// Refreshes every page that has already been loaded so timestamps remain
  /// coherent. If any page fails, the previous snapshot is kept intact.
  Future<void> refresh() async {
    if (_isLoading || _isLoadingMore) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();

    final loadedPages = _loadedPages();
    try {
      final pages = await Future.wait([
        for (var page = 1; page <= loadedPages; page++)
          _service.fetchMarkets(page: page, perPage: pageSize),
      ]);
      final combined = _mergePages(pages);
      final lastPage = pages.last;
      _snapshot = MarketSnapshot(
        quotes: combined,
        fetchedAt: _clock().toUtc(),
        providerUpdatedAt: _latestProviderUpdate(pages),
        nextPage: loadedPages + 1,
        hasMore: lastPage.quotes.length >= pageSize && loadedPages < maxPages,
      );
      _status = RateOriginInfo(
        origin: RateOrigin.live,
        updatedAt: _snapshot!.providerUpdatedAt ?? _snapshot!.fetchedAt,
      );
      _errorMessage = null;
      await _persistSafely();
    } catch (error, stackTrace) {
      developer.log(
        'Market refresh failed.',
        name: 'MarketsController',
        error: error,
        stackTrace: stackTrace,
      );
      _errorMessage = _friendlyError(error);
      final snapshot = _snapshot;
      if (snapshot != null) {
        _status = RateOriginInfo(
          origin: RateOrigin.cached,
          updatedAt: snapshot.providerUpdatedAt ?? snapshot.fetchedAt,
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

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;
    final current = _snapshot;
    if (current == null) {
      await refresh();
      return;
    }
    final page = current.nextPage;
    _isLoadingMore = true;
    _errorMessage = null;
    _notify();

    try {
      final next = await _service.fetchMarkets(page: page, perPage: pageSize);
      final combined = _mergeQuotes([...current.quotes, ...next.quotes]);
      _snapshot = MarketSnapshot(
        quotes: combined,
        fetchedAt: _clock().toUtc(),
        providerUpdatedAt: _latestProviderUpdate([current, next]),
        nextPage: page + 1,
        hasMore: next.quotes.length >= pageSize && page < maxPages,
      );
      _status = RateOriginInfo(
        origin: _status.isCached ? RateOrigin.cached : RateOrigin.live,
        updatedAt: _snapshot!.providerUpdatedAt ?? _snapshot!.fetchedAt,
      );
      await _persistSafely();
    } catch (error, stackTrace) {
      developer.log(
        'Loading more market pages failed.',
        name: 'MarketsController',
        error: error,
        stackTrace: stackTrace,
      );
      _errorMessage = _friendlyError(error);
    } finally {
      _isLoadingMore = false;
      _notify();
    }
  }

  Future<PriceHistory?> loadHistory(
    Currency currency,
    PriceHistoryRange range, {
    bool forceRefresh = false,
  }) {
    final key = _key(currency.code, range);
    final current = _historyStates[key];
    final freshEnough =
        current != null &&
        current.history != null &&
        current.status.isLive &&
        _clock().toUtc().difference(current.history!.fetchedAt.toUtc()) <
            historyTtl;
    if (!forceRefresh && freshEnough) {
      return Future.value(current.history);
    }
    final inflight = _historyRequests[key];
    if (inflight != null) return inflight;

    final request = _loadHistoryInternal(currency, range, key);
    _historyRequests[key] = request;
    return request.whenComplete(() {
      _historyRequests.remove(key);
    });
  }

  Future<PriceHistory?> _loadHistoryInternal(
    Currency currency,
    PriceHistoryRange range,
    String key,
  ) async {
    var state = _historyStates[key] ?? const MarketHistoryState();
    if (state.history == null) {
      try {
        final cached = await _storage.loadPriceHistory(currency.code, range);
        if (cached != null) {
          state = MarketHistoryState(
            history: cached,
            status: RateOriginInfo(
              origin: RateOrigin.cached,
              updatedAt: cached.fetchedAt,
            ),
          );
          _historyStates[key] = state;
          _notify();
        }
      } catch (error, stackTrace) {
        developer.log(
          'Could not load cached price history.',
          name: 'MarketsController',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    state = state.copyWith(isLoading: true, clearError: true);
    _historyStates[key] = state;
    _notify();

    try {
      final history = await _service.fetchPriceHistory(
        currency: currency,
        range: range,
      );
      state = MarketHistoryState(
        history: history,
        status: RateOriginInfo(
          origin: RateOrigin.live,
          updatedAt: history.fetchedAt,
        ),
      );
      _historyStates[key] = state;
      _notify();
      try {
        await _storage.savePriceHistory(history);
      } catch (error, stackTrace) {
        developer.log(
          'Could not persist price history.',
          name: 'MarketsController',
          error: error,
          stackTrace: stackTrace,
        );
      }
      return history;
    } catch (error, stackTrace) {
      developer.log(
        'Price history refresh failed.',
        name: 'MarketsController',
        error: error,
        stackTrace: stackTrace,
      );
      final message = _friendlyError(error);
      final existing = state.history;
      state = MarketHistoryState(
        history: existing,
        status: existing == null
            ? RateOriginInfo.unavailable(errorMessage: message)
            : RateOriginInfo(
                origin: RateOrigin.cached,
                updatedAt: state.status.updatedAt,
                errorMessage: message,
              ),
        errorMessage: message,
      );
      _historyStates[key] = state;
      _notify();
      return existing;
    }
  }

  int _loadedPages() {
    final current = _snapshot;
    if (current == null) return 1;
    return (current.nextPage - 1).clamp(1, maxPages);
  }

  List<MarketQuote> _mergePages(List<MarketSnapshot> pages) {
    return _mergeQuotes([for (final page in pages) ...page.quotes]);
  }

  List<MarketQuote> _mergeQuotes(List<MarketQuote> quotes) {
    final merged = <MarketQuote>[];
    final seen = <String>{};
    for (final quote in quotes) {
      if (!seen.add(quote.code)) continue;
      merged.add(quote);
    }
    return List.unmodifiable(merged);
  }

  DateTime? _latestProviderUpdate(List<MarketSnapshot> snapshots) {
    DateTime? latest;
    for (final snapshot in snapshots) {
      final value = snapshot.providerUpdatedAt;
      if (value != null && (latest == null || value.isAfter(latest))) {
        latest = value;
      }
    }
    return latest;
  }

  Future<void> _persistSafely() async {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    try {
      await _storage.saveMarketCache(snapshot);
    } catch (error, stackTrace) {
      developer.log(
        'Could not persist the market cache.',
        name: 'MarketsController',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  String _friendlyError(Object error) {
    return error is Exception
        ? error.toString().replaceFirst(RegExp(r'^Exception: '), '')
        : 'The market service failed unexpectedly.';
  }

  String _key(String code, PriceHistoryRange range) =>
      '${code.toUpperCase()}:${range.name}';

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

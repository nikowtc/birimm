// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/listed_asset.dart';
import 'rate_service_exception.dart';

abstract interface class AssetQuoteService {
  Future<AssetQuote> fetchQuote(ListedAsset asset);
}

/// Provider-backed quote service for precious metals (XAU, XAG) and listed
/// equities/indices.
///
/// Precious metals use free, keyless, CORS-enabled HTTPS endpoints so they work
/// identically on Flutter Web, Windows, and Android:
/// 1. Primary: `https://api.gold-api.com/price/{XAU|XAG}` (spot USD / troy oz)
/// 2. Fallback: `https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/usd.json`
///    and its Cloudflare Pages mirror `https://latest.currency-api.pages.dev/v1/currencies/usd.json`
///    (troy ounces per 1 USD, inverted to USD / troy oz).
///
/// Non-metal assets use the keyless Yahoo Finance chart endpoint (or an optional
/// HTTPS proxy [baseUrl]). Missing values are never fabricated.
class YahooFinanceAssetQuoteService implements AssetQuoteService {
  YahooFinanceAssetQuoteService({
    required http.Client client,
    DateTime Function()? clock,
    this.timeout = const Duration(seconds: 12),
    this.baseUrl,
  }) : _client = client,
       _clock = clock ?? DateTime.now;

  static final Uri _currencyApiPrimary = Uri.https(
    'cdn.jsdelivr.net',
    '/npm/@fawazahmed0/currency-api@latest/v1/currencies/usd.json',
  );
  static final Uri _currencyApiMirror = Uri.https(
    'latest.currency-api.pages.dev',
    '/v1/currencies/usd.json',
  );

  final http.Client _client;
  final DateTime Function() _clock;
  final Duration timeout;

  /// Optional HTTPS proxy base URL for a future server-side integration.
  final String? baseUrl;

  @override
  Future<AssetQuote> fetchQuote(ListedAsset asset) async {
    if (asset.isMetal) {
      return _fetchMetalQuote(asset);
    }
    return _fetchYahooQuote(asset);
  }

  Future<AssetQuote> _fetchMetalQuote(ListedAsset asset) async {
    RateServiceException? primaryError;
    try {
      return await _fetchGoldApiQuote(asset);
    } on RateServiceException catch (error) {
      primaryError = error;
    }

    for (final uri in [_currencyApiPrimary, _currencyApiMirror]) {
      try {
        return await _fetchCurrencyApiMetalQuote(asset, uri);
      } on RateServiceException catch (error) {
        primaryError ??= error;
      }
    }

    throw primaryError ??
        RateServiceException('Could not load metal quote for ${asset.symbol}.');
  }

  Future<AssetQuote> _fetchGoldApiQuote(ListedAsset asset) async {
    final symbol = asset.symbol.trim().toUpperCase();
    final uri = Uri.https(
      'api.gold-api.com',
      '/price/${Uri.encodeComponent(symbol)}',
    );
    final decoded = await _getJson(uri, includeUserAgent: false);
    if (decoded is! Map) {
      throw const RateServiceException(
        'The metal price response had an unexpected shape.',
      );
    }
    final json = Map<String, Object?>.from(decoded);
    final rawPrice = json['price'];
    final price = rawPrice is num ? rawPrice.toDouble() : null;
    if (price == null || !price.isFinite || price <= 0) {
      throw RateServiceException(
        'The metal provider returned no usable price for $symbol.',
      );
    }

    final rawUpdated = json['updatedAt'];
    final marketTime = rawUpdated is String
        ? DateTime.tryParse(rawUpdated)?.toUtc()
        : null;
    final rawCurrency = json['currency'];
    final currency = rawCurrency is String && rawCurrency.trim().isNotEmpty
        ? rawCurrency.trim().toUpperCase()
        : 'USD';

    return AssetQuote(
      asset: asset,
      price: price,
      currency: currency,
      marketTime: marketTime,
      fetchedAt: _clock().toUtc(),
    );
  }

  Future<AssetQuote> _fetchCurrencyApiMetalQuote(
    ListedAsset asset,
    Uri uri,
  ) async {
    final symbol = asset.symbol.trim().toUpperCase();
    final decoded = await _getJson(uri, includeUserAgent: false);
    if (decoded is! Map) {
      throw const RateServiceException(
        'The fallback metal response had an unexpected shape.',
      );
    }
    final json = Map<String, Object?>.from(decoded);
    final rawUsdMap = json['usd'];
    if (rawUsdMap is! Map) {
      throw const RateServiceException(
        'The fallback metal response did not contain USD rates.',
      );
    }
    final rawOuncesPerUsd = rawUsdMap[symbol.toLowerCase()];
    final ouncesPerUsd = rawOuncesPerUsd is num
        ? rawOuncesPerUsd.toDouble()
        : null;
    if (ouncesPerUsd == null || !ouncesPerUsd.isFinite || ouncesPerUsd <= 0) {
      throw RateServiceException(
        'The fallback provider returned no usable rate for $symbol.',
      );
    }
    final usdPerTroyOunce = 1 / ouncesPerUsd;
    if (!usdPerTroyOunce.isFinite || usdPerTroyOunce <= 0) {
      throw RateServiceException(
        'The fallback rate for $symbol was out of range.',
      );
    }

    final rawDate = json['date'];
    final marketTime = rawDate is String
        ? DateTime.tryParse(rawDate)?.toUtc()
        : null;

    return AssetQuote(
      asset: asset,
      price: usdPerTroyOunce,
      currency: 'USD',
      marketTime: marketTime,
      fetchedAt: _clock().toUtc(),
    );
  }

  Future<AssetQuote> _fetchYahooQuote(ListedAsset asset) async {
    final uri = _buildYahooUri(asset);
    final decoded = await _getJson(uri, includeUserAgent: !kIsWeb);
    if (decoded is! Map) {
      throw const RateServiceException(
        'The asset response had an unexpected shape.',
      );
    }
    final chart = decoded['chart'];
    if (chart is! Map) {
      throw const RateServiceException('The asset response had no chart data.');
    }
    final error = chart['error'];
    if (error != null) {
      throw RateServiceException(
        'The asset provider rejected ${asset.symbol}.',
      );
    }
    final results = chart['result'];
    if (results is! List || results.isEmpty || results.first is! Map) {
      throw RateServiceException('No quote was returned for ${asset.symbol}.');
    }
    final result = Map<String, Object?>.from(results.first as Map);
    final meta = result['meta'];
    if (meta is! Map) {
      throw RateServiceException(
        'No quote metadata was returned for ${asset.symbol}.',
      );
    }
    final metaJson = Map<String, Object?>.from(meta);

    final rawPrice =
        metaJson['regularMarketPrice'] ??
        metaJson['previousClose'] ??
        metaJson['chartPreviousClose'];
    final price = rawPrice is num ? rawPrice.toDouble() : null;
    if (price == null || !price.isFinite || price <= 0) {
      throw RateServiceException(
        'The provider returned no usable price for ${asset.symbol}.',
      );
    }

    final previousClose = _finite(
      metaJson['previousClose'] ?? metaJson['chartPreviousClose'],
    );
    var changePercent = _finite(metaJson['regularMarketChangePercent']);
    if (changePercent == null && previousClose != null && previousClose > 0) {
      changePercent = (price - previousClose) / previousClose * 100;
    }
    final marketTime = _time(metaJson['regularMarketTime']);
    final currency = metaJson['currency'] is String
        ? (metaJson['currency'] as String).trim().toUpperCase()
        : (asset.currencyCode ?? 'USD');

    return AssetQuote(
      asset: asset,
      price: price,
      currency: currency.isEmpty ? 'USD' : currency,
      previousClose: previousClose,
      changePercent: changePercent?.isFinite == true ? changePercent : null,
      marketTime: marketTime,
      fetchedAt: _clock().toUtc(),
    );
  }

  Uri _buildYahooUri(ListedAsset asset) {
    final symbolPath =
        '/v8/finance/chart/${Uri.encodeComponent(asset.providerSymbol)}';
    final base = baseUrl?.trim();
    if (base != null && base.isNotEmpty) {
      final baseUri = Uri.tryParse(base);
      if (baseUri == null ||
          baseUri.scheme != 'https' ||
          baseUri.host.isEmpty) {
        throw const RateServiceException(
          'Asset proxy URL must use a valid HTTPS address.',
        );
      }
      return baseUri.replace(
        path: '${baseUri.path}$symbolPath',
        queryParameters: const {'range': '1d', 'interval': '1d'},
      );
    }
    return Uri.https('query1.finance.yahoo.com', symbolPath, const {
      'range': '1d',
      'interval': '1d',
    });
  }

  Future<Object?> _getJson(Uri uri, {required bool includeUserAgent}) async {
    http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              if (includeUserAgent) 'User-Agent': 'Birimm/2.0',
            },
          )
          .timeout(timeout);
    } on TimeoutException catch (error) {
      throw RateServiceException(
        'The asset quote request timed out.',
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw RateServiceException(
        'Could not reach the asset quote provider.',
        cause: error,
      );
    } catch (error) {
      throw RateServiceException(
        'Could not reach the asset quote provider.',
        cause: error,
      );
    }

    if (response.statusCode == 429) {
      throw const RateServiceException(
        'The asset provider is rate limiting requests. Try again shortly.',
      );
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw RateServiceException(
        'The asset provider rejected the request (HTTP ${response.statusCode}).',
      );
    }
    if (response.statusCode != 200) {
      throw RateServiceException(
        'The asset provider returned HTTP ${response.statusCode}.',
      );
    }
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw RateServiceException(
        'The asset response was not valid JSON.',
        cause: error,
      );
    }
  }

  static double? _finite(Object? value) {
    if (value is! num) return null;
    final number = value.toDouble();
    return number.isFinite ? number : null;
  }

  static DateTime? _time(Object? value) {
    if (value is! num) return null;
    final seconds = value.toDouble();
    if (!seconds.isFinite || seconds <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      (seconds * 1000).round(),
      isUtc: true,
    );
  }
}

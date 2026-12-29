import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

const String exchangeRateApiUrl = 'https://www.exchangerate-api.com';
const String coinGeckoUrl = 'https://www.coingecko.com';
const String goldApiUrl = 'https://gold-api.com';
const String currencyApiUrl = 'https://github.com/fawazahmed0/exchange-api';
const String yahooFinanceUrl = 'https://finance.yahoo.com';

/// Returns a validated HTTPS [Uri], or `null` if [rawUrl] is malformed or uses
/// any non-HTTPS scheme (`http:`, `javascript:`, `file:`, etc.).
Uri? parseSafeExternalUri(String rawUrl) {
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    return null;
  }
  return uri;
}

/// Opens provider attribution links over HTTPS only, surfacing a localized
/// snackbar if the URL is rejected or the platform launcher fails.
Future<void> openExternalLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final message = context.l10n.linkOpenFailed;
  final uri = parseSafeExternalUri(url);
  if (uri == null) {
    messenger?.showSnackBar(SnackBar(content: Text(message)));
    return;
  }
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger?.showSnackBar(SnackBar(content: Text(message)));
    }
  } catch (_) {
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

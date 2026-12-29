<div align="center">

# Birimm

**Web, Windows ve Android için hesap makinesi odaklı çoklu para birimi uygulaması.**

[English](README.md) · [Türkçe](README.tr.md)

[![Web](https://img.shields.io/badge/Web-birimm.nicat.dev-6D28D9?style=for-the-badge)](https://birimm.nicat.dev)
[![Sürüm](https://img.shields.io/badge/Release-v2.0.0-111111?style=for-the-badge)](https://github.com/nikowtc/birimm/releases/latest)
[![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Windows%20%7C%20Android-222222?style=for-the-badge)](https://github.com/nikowtc/birimm/releases/latest)

</div>

---

Birimm her satırı tek bir **USD referansı** üzerinden dönüştürür ve toplamı bağımsız seçilen çıktı para biriminde gösterir. **Flutter** ile geliştirilmiştir; sade koyu kömür-krem arayüze (isteğe bağlı açık tema), tamamen yerel depolamaya ve şeffaf canlı/önbellek kur durumuna sahiptir — asla uydurma veya varsayılan kur göstermez.

## İndirme ve Web Sürümü

| Platform | Bağlantı | Notlar |
| --- | --- | --- |
| **Web** | [birimm.nicat.dev](https://birimm.nicat.dev) | Doğrudan tarayıcıda çalışır |
| **Android** | [Birimm-v2.0.0.apk](https://github.com/nikowtc/birimm/releases/latest) | İmzalı release APK (`dev.nicat.birimm`) |
| **Windows** | [Birimm-Windows.zip](https://github.com/nikowtc/birimm/releases/latest) | Klasörün tamamını çıkarıp `birimm.exe` dosyasını çalıştırın |

## Öne Çıkan Özellikler

- **Çok satırlı, USD referanslı hesaplayıcı** — İstediğiniz kadar fiat ve kripto satırı ekleyin; `.` / `,` ondalık ve işaretli değerleri destekler, boş satırları atlar, kur eksikse tahmin yürütmeden toplamı bekletir.
- **Piyasalar ve gerçek grafikler** — CoinGecko varlıklarına (sayfa başına 100, toplam 500'e kadar) göz atın, arama/filtre/sıralama yapın, **24s / 7g / 30g** grafiklerini ve özel **Fiat** / **Metaller** sekmelerini inceleyin.
- **Favoriler ve Geçmiş** — Gerçek fiat/kripto varlıkları favorilere ekleyin; geçmişte 100'e kadar hesaplama anlık görüntüsünü saklayıp **kayıtlı sonucu** **güncel kurla yeniden hesaplamayla** karşılaştırın.
- **8 Arayüz Dili** — Türkçe, İngilizce, Rusça, İspanyolca, Fransızca, Basitleştirilmiş Çince, Japonca ve Brezilya Portekizcesi.
- **Koyu, Açık ve Sistem temaları** — Masaüstünde kenar çubuğu, mobilde alt gezinme çubuğu.
- **Tamamen yerel gizlilik** — Tercihler, favoriler, geçmiş ve önbellekler `shared_preferences` ile yalnızca cihazınızda tutulur; hesap veya bulut senkronizasyonu yoktur.

## Veri Kaynakları

- **Fiat kurları:** [ExchangeRate-API](https://www.exchangerate-api.com/) (`https://open.er-api.com/v6/latest/USD`) — açılışta eskiyse ve açıkken saatte bir yenilenir.
- **Kripto kurları ve piyasalar:** [CoinGecko](https://www.coingecko.com/) — yoğun kullanımda IP sınırına takılmamak için `--dart-define=COINGECKO_API_KEY=your_demo_key` ile ücretsiz Demo API anahtarı verilebilir.

Sağlayıcıya ulaşılamadığında Birimm son geçerli veriyi korur, zaman damgasıyla **Önbellek (Cached)** olarak işaretler veya doğrudan **Kullanılamıyor (Unavailable)** durumunu gösterir. Kurlar bilgi amaçlıdır, yatırım tavsiyesi değildir.

## Kaynak Koddan Derleme

```powershell
flutter pub get

# Yerelde çalıştır
flutter run -d windows

# Release build
flutter build web --release
flutter build windows --release
flutter build apk --release
```

> Uyumluluk için iç Dart paket adı `calc2` olarak kalmıştır; Android paket kimliği `dev.nicat.birimm`, Windows çalıştırılabilir dosyası `birimm.exe`, kullanıcıya görünen marka adı ise **Birimm**'dir.

## Bilinen Kısıtlamalar

- CoinGecko'nun anahtarsız genel API'si IP hız sınırına tabidir.
- Fiat kurları ücretsiz katmanda yaklaşık günde bir güncellenir.
- Hesaplayıcıda doğrudan satır girişi için 18 seçili kripto varlık yer alır; Piyasalar 500 varlığa kadar sayfalanır.
- Görüntü yuvarlamalı `double` aritmetiği kullanır — günlük hesap makinesi içindir, muhasebe defteri yerine geçmez.

## Geliştirici

**nikowtc** tarafından geliştirilmiştir · [nicat.dev](https://nicat.dev)

Üçüncü taraf paketler ve veri sağlayıcılar kendi lisans ve koşullarına tabidir. Tüm hakları saklıdır — bu deponun kaynak kodunun izinsiz kopyalanması, dağıtılması veya ticari kullanımı için lisans verilmemiştir.

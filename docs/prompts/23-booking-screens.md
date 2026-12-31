# [23] Rezervasyon Ekranları

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu gelecek, geçmiş ve iptal edilmiş rezervasyonlarını görür, ayrıntısını açar ve süresi içinde iptal eder. Sahip, çalışan ve yönetici rezervasyonu müşterisiyle görür, müşteriyi arar ve gerekçe yazarak iptal eder.
- **Karşılanan gereksinimler:** FR-23 (yol tarifi), FR-30 (müşteri bilgisi), FR-31, FR-36 (kesinleşen rezervasyonun gösterilmesi), FR-41, FR-42, FR-44, FR-69, FR-70 (çalışanın görmesi ve iptali)
- **Kapsam dışı:**
  - Puan, "Değerlendir" ve "Değerlendirmen" → 25
  - İlan etiketleri, "İlanım" ve "İlan açıp oyuncu ara" satırları, iptal penceresindeki ilan cümlesi → 28
  - Bildirimden açılma → 38

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `16-calendar-screen.md`, `19-booking-management-api.md`, `21-pitch-screen.md`, `22-payment-screen.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider` (`setData`, `refresh`), `RefreshOnReturn`, `AppRoutes`, `screenBuilders`, `UserRole`
  - 05 → `MainHeader`, `InnerHeader`, `AppTabs`, `BookingCard`, `StatusTag`, `DetailTitle`, `SectionTitle`, `InfoCard`, `RowCard`, `AppRow`, `NoteText`, `InfoBox`, `FormBody`, `showConfirmSheet`, `AppStrip`, `PagedProvider`, `PagedList`, `StateBuilder`, `StatusView`, `SkeletonBox`, `SkeletonCard`, `Formats`
  - 07 → `UserRole.fromCode`, `FakeApi`, `TestApp`; 13 → sekme başına liste düzeni, `Formats.today()`, `showReasonSheet`
  - 19 → liste, ayrıntı ve iptal adresleri
  - 21 → `BookingRepository`, `MapLink`
- **Bu ekranları açanlar:** 16 (Takvim'deki rezervasyon), 22 ("Rezervasyonu gör"); ikisinde de geçici ekranın yerine artık bu ekran açılır
- **Diğer modüllere verdikleri:**
  - `BookingSummary`, `BookingDetail` ve ekranların oyuncu bölümü → 25, 28
  - `/bookings/:bookingId` → 38

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Sekme çubuğu, Rezervasyon kartı, Durum etiketi, Bilgi kartı, Satır kartı, Dış bağlantı satırı, Tehlikeli satır, Onay penceresi), Yazım biçimleri, 4. Ortak durumlar, Ekran 11, Ekran 12 |
| [docs/02](../02-functional-requirements.md) | FR-23, FR-30, FR-31, FR-41, FR-42, FR-44, FR-69, FR-70 |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki rezervasyon tablosu, 5. Duruma bağlı yetkiler |
| [19](19-booking-management-api.md) | 5. Teknik sözleşme: API, hata kodları |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/phone_link.dart` | yeni | Numarayı arama uygulamasında açma |
| `lib/core/booking_text.dart` | yeni | `BookingText`: gün, saat, iptal tarihi, iptal eden ve iptal edilememe yazıları |
| `lib/core/routing/screen_builders.dart` | değişecek | `/bookings`, `/bookings/:bookingId` |
| `lib/models/booking_summary.dart`, `booking_detail.dart` | yeni | 19'un cevapları, `BookingTab` |
| `lib/repositories/booking_repository.dart` | değişecek | `list`, `detail`, `cancel`, `staffCancel` |
| `lib/providers/bookings_provider.dart`, `booking_detail_provider.dart` | yeni | Üç sekme; ayrıntı ve iptal |
| `lib/screens/bookings/bookings_screen.dart` | yeni | Ekran 11 |
| `lib/screens/bookings/booking_detail_screen.dart`, `player_section.dart`, `staff_section.dart`, `cancel_sheet.dart` | yeni | Ekran 12, role göre bölümleri, iptal penceresi |
| `lib/screens/bookings/booking_info_card.dart`, `cancel_row.dart` | yeni | İki bölümün ortak parçaları: tarih, saat ve tutar kartı; "Rezervasyonu iptal et" satırı |
| `test/support/test_app.dart`, `calendar_screen.dart` | değişecek | Takvim'in, işletmenin ve sahanın testlerinde Rezervasyon ayrıntısı geçici ekrandır; yoksa o testler onun isteğini de bekler |
| `test/support/booking_json.dart`, `booking_screens.dart` | yeni | 19'un örnek cevapları; ekranı açan ve okuyan yardımcılar |
| `test/core/phone_link_test.dart`, `test/models/booking_test.dart`, `test/screens/bookings/` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [19'daki](19-booking-management-api.md#api) dört adres kullanılır.
- **Repository:** `list(tab, page)`, `detail(id)`, `cancel(id)` (gövdesiz), `staffCancel(id, reason)`. İki iptal de güncel `BookingDetail` döndürür. Tanınmayan rol, durum veya kaynak ve eksik alan `ServerError`'dur. Birbirini tutmayan cevap da öyledir: `CANCELLED` iken `cancellation`'ın, telefon rezervasyonunda `enteredByName`'in, `customer` doluyken iptal edenin adının olmaması. 24 ve 26'nın eklediği alanlar okunmaz.

### Rezervasyonlarım

- **`BookingsProvider`:** 13'teki işletme listesi gibi her sekme için ayrı `PagedProvider`. Sekme ilk seçildiğinde `load()`, sonraki seçilişlerinde `refresh()`; dönünce yalnız açık sekme yenilenir. Kaydırma yeri 05'teki `PagedList` kuralına uyar.
- **İptal etiketi**, `cancelledByRole`'den yazılır; ton ve yazılar docs/05 Ekran 11'dedir:

  | Rol | Kim |
  |---|---|
  | `PLAYER` | Sen |
  | `OWNER`, `EMPLOYEE` | İşletme |
  | `ADMIN` | Yönetici |

  Ayrıntıdaki "İptal eden" oyuncuda aynı eşlemeyi, diğer rollerde `cancellation.name`'i kullanır.

### Rezervasyon ayrıntısı

- **`BookingDetailProvider(id)`:** `LoadProvider<BookingDetail>`; `cancelBooking({reason})`. `reason` `null` ise oyuncunun, değilse işletmenin adresine gider.
- **Hangi görünüm:** `customer` `null` ise oyuncunun, değilse işletme ve yönetici görünümü çizilir. Oturumdaki role ayrıca bakılmaz.
- **Hangi hâl:** `status`, `started`, `ended` ve `cancellable` kullanılır; telefonun saatiyle karşılaştırma yapılmaz.

  | Oyuncuda | Görünüm |
  |---|---|
  | `CANCELLED` | İptal edilmiş hâli |
  | `ended` | Geçmiş sütunu |
  | `cancellable` | Gelecek sütunu, iptal satırıyla |
  | `started` | Gelecek sütunu, "Maç oynanıyor, artık iptal edilemez." notuyla |
  | Diğer | Gelecek sütunu, "Maça 3 saatten az kaldığı için iptal edilemez." notuyla |

  İşletme ve yöneticide iptal satırı yalnız `cancellable` iken vardır.
- **Tarihler:** `startsAt`, `cancelledAt` ve `refundedAt` önce `Formats.turkey` ile çevrilir.
- **Yol tarifi:** `MapLink.open("açık adres, ilçe, il")`.
- **`PhoneLink.open(telefon)`:** `tel:+905550000009` adresini `LaunchMode.externalApplication` ile açar; açılamazsa veya `PlatformException` gelirse `false` döner. `launchUrl`, testte değiştirilebilen `PhoneLink.launch` işlevinden çağrılır.

### İptal

Oyuncuda `showConfirmSheet` açılır, bilgi kutusu `extra`'dadır. İşletme ve yöneticide 13'teki `showReasonSheet` açılır.

| Cevap | Ne olur |
|---|---|
| 200 | Cevap `setData` ile yazılır, pencere kapanır; ayrıntı yeniden istenmez |
| `BOOKING_ALREADY_CANCELLED` | Aynı istek içinde `detail(id)` okunur ve başarı gibi işlenir. Okunamazsa pencere açık kalır ve o hata yazar |
| `CANCEL_WINDOW_CLOSED`, `MATCH_STARTED` | Pencere açık kalır, docs/05'teki yazı `errorText` ile çıkar |
| `VALIDATION_FAILED` | `reason` yazısı metin alanında |
| Diğer | 05'teki genel kural |

İstek en az bir kez hata aldıysa ve pencere iptal edilmeden kapandıysa `refresh()` çağrılır.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, repository metotlarını, `PhoneLink`'i ve testini yaz.
   - Kontrol: `flutter test test/core/phone_link_test.dart test/models/booking_test.dart` → geçer
2. Rezervasyonlarım ekranını yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/bookings` → liste testleri geçer
3. Rezervasyon ayrıntısını oyuncu ve işletme bölümleriyle yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/bookings` → ayrıntı testleri de geçer
4. İptal penceresini yaz.
   - Kontrol: `flutter test` → bütün testler geçer
5. Uygulamayı çalışan backend'le oyuncu, çalışan ve yönetici hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **İptal cevabı yolda kaybolursa:** İptal gerçekleşmiş olabilir. "İptal et"e yeniden basınca `BOOKING_ALREADY_CANCELLED` gelir ve ekran iptal edilmiş hâline geçer; "Vazgeç" denince ekran yenilenir.
- **Geç gelen eski ayrıntı:** İptalden önce başlamış yenilemenin cevabı iptali ezmez; `setData` süren isteği geçersiz sayar (04).
- **Ayrıntı açıkken 3 saatin altına inilirse:** İptal satırı ekranda kalır; basınca backend reddeder. Pencere kapanınca satırın yerine not gelir.
- **İptalden sonra liste:** Kart Gelecek'ten çıkar, İptal edilmiş'e geçer. O sekme açıldığında kendi yenilemesiyle görünür.
- **Maç listedeyken biterse:** Kart, liste yenilenene kadar Gelecek'te durur; ayrıntısı doğru hâliyle açılır.
- **Ödemeden gelince:** Geri basınca Ödeme değil Saha sayfası açılır (22).
- **Saha yayından kalkmışsa:** Ayrıntı açılır; "Saha sayfası" 21'deki "Saha şu an yayında değil" görünümünü gösterir.
- **Arama uygulaması olmayan tablet:** Şerit çıkar, uygulama kapanmaz.
- **Uzun gerekçe:** 500 karakter bilgi kartında satır kırılarak bütünüyle görünür.

## 8. Sınırlar

- İptal edilip edilemeyeceğine telefonda karar verilmez; `cancellable` kullanılır.
- Oyuncuya işletmede kimin iptal ettiği, işletmeye oyuncunun iadesi ve müşterinin e-postası gösterilmez.
- Sahip, çalışan ve yönetici için rezervasyon listesi eklenmez (19).
- İptali geri alma, saat değiştirme ve rezervasyonu takvime ekleme yazılmaz.
- 25 ve 28'in parçaları için boş yer, pasif satır veya geçici yazı konmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `phone_link_test`: adres `tel:+905550000009`'dur; `PlatformException` gelirse `false` döner
- [ ] `booking_test`: iki cevap okunur; 5. bölümdeki beklenmeyen cevapların hepsi `ServerError` olur
- [ ] `bookings_screen_test` (FR-31):
  - Kart, tarih kutusu, "saha adı · ilçe", saat ve tutarla çizilir; dokununca `/bookings/40` açılır
  - Üç sekme doğru `tab`'ı ister, her birinin boş yazısı farklıdır; dört iptal rolü doğru etiketi ve tonu alır
  - Yükleme, bağlantı ve sunucu hatası docs/05'teki gibidir; 21. kayıt ikinci sayfadan tekrarsız gelir (FR-64)
  - Sekmeye dönünce iskelet çıkmaz, liste arkada yenilenir; iptalden dönünce kart kalkar; dönüşte bağlantı yoksa eski liste kalır
- [ ] `booking_detail_screen_test`, oyuncu:
  - Gelecek, 3 saatten az, süren, oynandı ve iptal edilmiş hâlleri Ekran 12'deki parçalarla çizilir; olmayan parçanın yeri boş kalmaz (FR-41)
  - İptal edilmişte iptal eden, tarih, başkası iptal ettiyse gerekçe, iade tutarı ve tarihi yazar (FR-44)
  - "Yol tarifi" sahanın adresini açar, açılamazsa şerit çıkar (FR-23); saha sayfasından dönünce ayrıntı yenilenir
  - 28 Aralık 21:00 UTC'de başlayan maçın tarihi "Sal 29 Aralık", saati "00:00–01:00" yazar
- [ ] `booking_detail_screen_test`, işletme ve yönetici:
  - Üç rolde müşterinin adı, telefonu ve kaynak yazar (FR-30, FR-69); telefon rezervasyonunda "tesiste ödenir" ve girenin adı görünür
  - Numara arama uygulamasını açar, açılamazsa şerit çıkar; başlamış ve iptal edilmiş rezervasyonda iptal satırı yoktur (FR-42)
  - 31 Aralık 22:00 UTC'deki iptal "1 Ocak" yazar
- [ ] `booking_cancel_test`:
  - Oyuncunun isteği gövdesiz, işletmeninki kırpılmış gerekçeyle gider; istek sürerken pencere kapanmaz (FR-41, FR-42)
  - Boş veya yalnız boşluk gerekçede istek gitmez; yazınca hata kalkar
  - `CANCEL_WINDOW_CLOSED` ve `MATCH_STARTED` yazıları pencerede çıkar, yazılan gerekçe kalır; kapatınca ekran yenilenir
  - Başkası iptal ettiyse pencere yazısız kapanır, iptal eden ve gerekçe görünür
  - Bağlantı koptuktan sonra yeniden basınca da "Vazgeç" deyince de ekran gerçek durumu gösterir
  - İptalden önce başlamış yenilemenin geç cevabı ekranı değiştirmez
  - İptal penceresi açıkken oturum düşerse Giriş açılır, hata oluşmaz
- [ ] `bookings_layout_test`: iki ekran ve pencere 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 140 karakterlik adla, 500 karakterlik gerekçeyle, klavye açıkken ve iki temada taşmaz (FR-65)
- [ ] Telefonda: oyuncu ödediği rezervasyonu listede görür ve iptal eder; iade tutarı ve tarihi çıkar, saat saha sayfasında yeniden boştur (FR-43)
- [ ] Telefonda: çalışan takvimden rezervasyonu açar, müşteriyi arama uygulamasında açar, gerekçeyle iptal eder; oyuncu gerekçeyi görür. Yönetici aynısını İşletmeler'den açtığı takvimde yapar (FR-42, FR-69)
- [ ] Telefonda: sahibi askıya alınmış işletmenin çalışanı rezervasyonu görür ve iptal eder (FR-70)

## 10. Çıktılar

- Oyuncunun üç sekmeli Rezervasyonlarım ekranı
- Dört rolün kullandığı Rezervasyon ayrıntısı
- İade bilgisini gösteren oyuncu iptali, gerekçeli işletme ve yönetici iptali

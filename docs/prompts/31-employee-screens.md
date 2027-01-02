# [31] Davet ve Çalışan Ekranları

## 1. Amaç ve kapsam

- **Hedef:** Sahip telefondan çalışan davet eder, yeni kod gönderir, daveti iptal eder ve çalışan çıkarır. Davet edilen kişi koduyla çalışan olur: hesabı yoksa hesap açar, pasifse yeni parola belirler, oyuncuysa giriş yapıp kabul eder.
- **Karşılanan gereksinimler:** FR-01 (davetle açılan hesabın telefonu ve parolası), FR-03 (hesap durumları), FR-13, FR-14, FR-66, FR-67, FR-70 (askıdaki işletmenin daveti)
- **Kapsam dışı:**
  - Davet, kabul ve çıkarma kuralları → 30; bu prompt yalnız ekranlarını yazar
  - Çalışanın gördüğü Takvim → 16; Sahalar → 14
  - Oyuncunun engelleyen kayıtlarını bitirdiği ekranlar → 22, 23, 29

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `30-employee-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider` (`setData`, `refresh`), `RefreshOnReturn`, `AppRoutes`, `screenBuilders`
  - 05 → `FormBody`, `InnerHeader`, `StepLine`, `CodeField`, `PhoneField`, `PasswordField`, `RowForm`, `SectionTitle`, `NoteText`, `AppCard`, `LinedColumn`, `PersonRow`, `RecordRow`, `AppRow`, `InfoBox`, `StatusTag`, `BottomBar`, `SheetFrame`, `showAppSheet`, `showConfirmSheet`, `AppStrip`, `StateBuilder`, `StatusView`, `SkeletonBox`, `ActionState`, `FormErrors`, `Formats`, `TurkishText`
  - 07 → `SessionProvider` (`open`, `expire`), `AuthRepository.login`, `LoginProvider`, `FieldRules`, `FormProvider`, `StepFormProvider`, `FormSender`, `StepScaffold`, `FakeApi`, `TestApp`, `FormTester`
  - 13 → `FormAnchors`, `Formats.today()`
  - 30 → sekiz adresli davet ve çalışan API'si
- **Bu ekranları açanlar:** Giriş'teki "Davet kodum var", Hesabım'daki "Çalışan davetini kabul et" ve "Çalışanlar" (07); geçici ekranların yerine artık bu ekranlar açılır
- **Diğer modüllere verdikleri:** Yok

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Davet kartı, Kişi satırı, Kayıt satırı, Satır formu, Kod alanı, Kayan form penceresi, Onay penceresi, Alt çubuk, Durum görünümü), Yazım biçimleri, 4. Ortak durumlar, 5. bölümün ortak alan hataları, Ekran 1, 4, 20 |
| [docs/02](../02-functional-requirements.md) | FR-01, FR-13, FR-14, FR-66, FR-67, FR-70 |
| [docs/06](../06-authentication-authorization.md) | 2. Hesap durumları, 3. bölümdeki çalışan satırları |
| [07](07-account-screens.md) | 5. Teknik sözleşme: provider'lar, hataların gösterilmesi, girişten sonra dönülecek adres |
| [30](30-employee-api.md) | 5. Teknik sözleşme: API, durumlar, hata kodları |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/app.dart` | değişecek | `PendingInvitation` uygulama genelinde `Provider` olur |
| `lib/core/routing/screen_builders.dart` | değişecek | `/invitation`, `/account/employees` |
| `lib/core/field_rules.dart` | değişecek | `emailKey(email)`: kırpılmış, küçük harfli e-posta |
| `lib/models/staff.dart`, `invitation.dart` | yeni | `Staff`, `Employee`, `StaffInvitation`, `InvitationRecipient`, `NewInvitation`; `InvitationStep`, `InvitationBlocker` ve enum'lar |
| `lib/repositories/staff_repository.dart`, `invitation_repository.dart` | yeni | 30'un sahip ve davet edilen kişi adresleri |
| `lib/repositories/auth_repository.dart` | değişecek | Oturum cevabını okuyan `readSession`; daveti kabul de kullanır |
| `lib/providers/pending_invitation.dart` | yeni | Girişe giden davetlinin e-postası ve kodu |
| `lib/providers/invitation_provider.dart`, `staff_provider.dart` | yeni | İki ekranın durumu |
| `lib/providers/login_provider.dart` | değişecek | Davetlinin girişinden sonra Daveti kabul et |
| `lib/screens/account/login_screen.dart` | değişecek | "Davet kodum var"dan dönünce e-postanın dolması |
| `lib/widgets/cards/invitation_card.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) Davet kartı |
| `lib/widgets/cards/invitation_tags.dart` | yeni | `invitationTag`, `recipientTag` |
| `lib/screens/account/invitation_screen.dart`, `invitation_result_views.dart` | yeni | Adımlar; engel listesi ve durum görünümleri |
| `lib/screens/business/staff_screen.dart`, `invite_sheet.dart`, `recipient_sheet.dart` | yeni | Çalışanlar, davet formu, kişi penceresi |
| `lib/screens/business/invite_form.dart`, `invite_row.dart` | yeni | Davet formunun durumu ve bir kişisi |
| `test/support/gallery.dart` | değişecek | Davet kartı: açık, dolu, süresi dolmuş; dokunulan ve dokunulmayan kişiyle |
| `test/widgets/gallery_test.dart`, `cards_test.dart` | değişecek | Davet kartı |
| `test/support/invitation_screen.dart`, `staff_screen.dart`, `staff_json.dart` | yeni | Ekranları açan yardımcılar, örnek cevaplar |
| `test/models/staff_test.dart`, `test/providers/pending_invitation_test.dart`, `test/screens/account/invitation_screen_test.dart`, `invitation_login_test.dart`, `invitation_layout_test.dart`, `test/screens/business/staff_screen_test.dart`, `invite_sheet_test.dart`, `staff_layout_test.dart` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [30'daki](30-employee-api.md#api-sahip) sekiz adres kullanılır. Tanınmayan enum değeri `ServerError`'dur.

### Daveti kabul et

Ekran açılırken oturum varsa oyuncunun tek adımı, yoksa iki adım çizilir; seçim ekran kapanana kadar değişmez.

`InvitationProvider`, 07'deki `StepFormProvider`'dır: adım (1–2), `asksPhone`, e-posta, kod, sonuç. Sonuç `InvitationRefused(refusal)` veya `InvitationBlocked(blockers)`'tır.

| İşlem | İstek | Başarılıysa |
|---|---|---|
| `verify(email, code)` | `verify`; e-posta kırpılır | `REGISTER` ve `SET_PASSWORD` 2. adımı açar; `LOGIN` "Önce giriş yap" görünümünü |
| `accept(phone, password)` | `accept`; `phone` yalnız `REGISTER`'da gönderilir | `session.open`; yönlendirme 07'deki gibidir |
| `acceptAsPlayer(code)` | `accept-as-player` | `session.expire(token)`: backend oturumları kapatmıştır, Giriş şeritle açılır |

| Kod | Görünüm |
|---|---|
| `INVALID_CODE` | 1. adım, hatalı kod alanı; yazılan e-posta ve kod kalır |
| `PHONE_ALREADY_REGISTERED`, `VALIDATION_FAILED` | `fieldErrors` alanlara yazılır. `email` veya `code` varsa 1. adıma dönülür |
| `INVITATION_FULL` | "Kontenjan doldu" |
| `INVITATION_BLOCKED` | Engel listesi; `blockers` hata gövdesinden okunur, sırası değişmez |
| `LOGIN_REQUIRED` | "Önce giriş yap" |
| `OWNER_CANNOT_JOIN`, `ADMIN_CANNOT_JOIN`, `ALREADY_WORKING`, `ACCOUNT_SUSPENDED`, `INVITATION_UNAVAILABLE` | "Daveti kabul edemezsin"; docs/05'teki tablonun sırasıyla sahip, yönetici, çalışan, askıdaki hesap ve askıdaki işletme satırı |

- **Sonuç görünümü** formun yerine çizilir; adım sayısı ve ilerleme çizgisi yoktur. "Tamam" ve geri tuşu ekranı kapatır.
- **Geri:** 2. adımdan 1. adıma dönülür. Kabul isteği sürerken geri tuşu çalışmaz; `PopScope` ile.

### Girişe gidip dönme

`PendingInvitation`: `keep(email, code)`, `email`, `belongsTo(email)`, `take(email)`, `clear()`. E-postalar `FieldRules.emailKey` ile karşılaştırılır. `take` kodu yalnız e-posta tutuyorsa verir, her durumda siler.

1. "Önce giriş yap" görünümündeki "Giriş yap", `keep` çağırır ve ekranı `true` ile kapatır.
2. Giriş, `true` ile dönen `push`'tan sonra e-postayı doldurur, parolayı boşaltır. Başka yolla dönülürse alanlara dokunmaz.
3. `LoginProvider`, giriş yapılan e-posta `belongsTo` ise oturumu `returnTo: AppRoutes.invitation` ile açar. Değilse `clear()` çağırır ve Giriş'in kendi `returnTo`'suyla sürer.
4. Daveti kabul et, oyuncuyla açılınca `take(oturumdaki e-posta)` ile kod alanını doldurur; istek kendiliğinden gitmez.

### Çalışanlar

`StaffProvider`, `LoadProvider<Staff>`'tir; çalışan da davet de yoksa boştur. Her işlemin cevabı kadronun son hâlidir ve `setData` ile yazılır; liste yeniden istenmez.

- **Alt çubuk** yalnız dolu ve boş durumda vardır; yüklenirken ve hata görünümünde yoktur.
- **Tarihler** `Formats.turkey` ve `Formats.today()` ile: `dateSince`, `dateUntil`, `dateAt`.
- **Etiketler:** `invitationTag(status)`, `recipientTag(status)`; durum cevaptan gelir, telefonun saatiyle karşılaştırılmaz.

  | Kişinin `status`'u | Yazı | | Davetin `status`'u | Yazı |
  |---|---|---|---|---|
  | `WAITING`, `NOT_SENT`, `LOCKED` | "Bekliyor", "Kod gitmedi", "Kod kilitlendi" | | `OPEN` | "Açık" |
  | `ACCEPTED`, `CANCELLED` | "Kabul etti", "İptal ettin" | | `FULL` | "Doldu" |
  | `EXPIRED`, `FULL` | "Süresi doldu", "Geçersiz" | | `EXPIRED` | "Süresi doldu" |

- **`InvitationCard(title, description, tag, people)`:** Kişinin değerleri ad, e-posta, etiket ve `onTap`; `onTap` yalnız `WAITING`, `NOT_SENT` ve `LOCKED`'dadır, `null` ise ok çizilmez.
- **Kişi eksi simgesinin** ekran okuyucu yazısı "<çalışanın adı> çıkar"dır.
- **Kişi penceresi:** "Yeni kod gönder" sürerken satırda küçük yükleniyor işareti döner, pencere kapanmaz ve iptal seçilemez. Şerit pencere kapandıktan sonra çıkar. "Daveti iptal et" önce pencereyi kapatır, sonra onay penceresini açar.

| İşlem | Kod | Ne olur |
|---|---|---|
| Yeni kod | `EMAIL_NOT_SENT` | Pencere kapanır, "Kod gönderilemedi." şeridi çıkar, `refresh()` çağrılır: kişi artık `NOT_SENT`'tir |
| | Bağlantı veya sunucu hatası | Pencere kapanır, genel şerit çıkar, `refresh()` çağrılır |
| Yeni kod, iptal | `INVITATION_CHANGED` | Aynı işlem içinde liste okunur, pencere kapanır, docs/05'teki bilgi şeridi çıkar |
| İptal, çıkarma | Diğer | Onay penceresi açık kalır, yazı içindedir. Pencere sonra "Vazgeç" ile kapanırsa `refresh()` çağrılır; hiç hata alınmadıysa çağrılmaz |

### Davet formu

- **Durum** `InviteForm`'dadır (`FormProvider`): aranan sayı, satırlar, gönderme, kodu gitmeyen kişi sayısı.
- **Satır:** Ad ve e-posta `controller`'ları, `FormErrors` ve `FormAnchors` tek nesnededir (`InviteRow`); [28'deki `AdRow`](28-ad-list-screens.md) kalıbı. Silinen satır hatasını da götürür.
- **Sayı alanı** yalnız rakam ve en çok 2 hane alır. Kişi eklenince alanın hatası silinir.
- **Telefonda denetlenenler:** docs/05'teki tablonun "zaten işletmenin çalışanı" dışındaki bütün satırları. Yinelenen e-postanın yazısı ikinci satırdadır; karşılaştırma `FieldRules.emailKey` iledir. Hata varsa istek gitmez, pencere ilk hatalı alana kayar.
- **Gönderme:** Ad ve e-posta kırpılır. İstek sürerken form `AbsorbPointer` ile dokunmaya kapalıdır, pencere kapanmaz.
- **Hata:** `fieldErrors`'taki `people[1].email` gönderilen sıradaki satıra yazılır; ekranda karşılığı olmayan alan hatası sunucu hatası gibi düğmenin üstünde yazar. `INVITATION_NOT_SENT` ana düğmenin üstünde docs/05'teki yazıyı gösterir; kod hiç kimseye gitmemiştir.
- **Bazı kodlar gitmediyse:** Cevap yine 201'dir. Pencere kapanır; cevaptaki ilk davetin `NOT_SENT` kişileri sayılır, 0 değilse docs/05'teki bilgi şeridi çıkar.
- **Cevabı gelmeyen davet:** Bağlantı veya sunucu hatasında davet kaydedilmiş olabilir. Pencere açılırken görünen davetlerin kimlikleri saklanır. Böyle bir hatadan sonraki denemede önce liste istenir: önceden olmayan, aynı sayıda çalışan arayan ve aynı e-postalara giden davet varsa yeni istek gönderilmez, pencere başarı gibi kapanır. Bu davette e-postalar hâlâ gidiyor olabilir; `NOT_SENT` kişi olsa da şerit çıkmaz, etiket yeter. Liste de alınamazsa yeni istek gönderilmez, hata pencerede yazar.
- Hata alındıktan sonra pencere gönderilmeden kapatılırsa `refresh()` çağrılır; hiç hata alınmadıysa çağrılmaz.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, iki repository'yi ve `PendingInvitation`'ı yaz.
   - Kontrol: `flutter test test/providers/pending_invitation_test.dart` → geçer
2. Daveti kabul et ekranını sonuç görünümleriyle yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/account/invitation_screen_test.dart` → geçer
3. Giriş ekranını ve `LoginProvider`'ı değiştir.
   - Kontrol: `flutter test test/screens/account` → 07'nin testleri dahil geçer
4. Davet kartını yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
5. Çalışanlar ekranını ve pencerelerini yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
6. Uygulamayı çalışan backend'le bir sahip, bir oyuncu ve hesabı olmayan bir e-postayla dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **Kabul tamamlandı, cevap yolda kayboldu (girişsiz):** Yeniden deneme `ALREADY_WORKING` alır, oysa kişi az önce bu davetle çalışan olmuştur. Yalnız önceki deneme bağlantı veya sunucu hatasıyla bittiyse, yazılan e-posta ve parolayla `AuthRepository.login` denenir; başarılıysa oturum açılır, parola tutmazsa `ALREADY_WORKING` görünümü çıkar. Kod yeniden doğrulanınca önceki deneme unutulur; giriş denenmez.
- **Aynı durum oyuncuda:** Yeniden deneme 401 alır; `ApiClient` oturumu düşürür ve başarılı kabuldeki gibi Giriş açılır.
- **Kod 2. adımda geçersizleşirse:** Süre dolmuş, sahip iptal etmiş veya yeni kod göndermiş olabilir; ayrılmaz, aynı yazı çıkar.
- **1. adımdan sonra oyuncu olan hesap:** `accept` `LOGIN_REQUIRED` alır, giriş görünümüne geçilir.
- **Uygulama kapanırsa** `PendingInvitation` silinir; kişi kodu yeniden yazar.
- **Kişi penceresi açıkken davet kabul edilirse:** Pencere eski durumu gösterir; işlem `INVITATION_CHANGED` alınca liste düzelir.
- **Son çalışan çıkarılınca** daveti "Kabul etti" kişisiyle listede kalır; boş durum yalnız davet de yoksa görünür.
- **Uzun ad ve e-posta:** Davet kartında tek satırda "…" ile kesilir, kişi satırında alta iner.
- **Kısa ekran:** `FormBody` alttaki düğmeyi ekrana girince oluşturur; testte önce kaydırılır.

## 8. Sınırlar

- Davet kodu adrese, kayda veya güvenli depoya yazılmaz; yalnız `PendingInvitation`'da durur. Sahibin ekranında kod gösterilmez.
- Hesabın sahip, yönetici veya çalışan olduğu yalnız davet edilen kişiye yazılır; sahibin ekranında bununla ilgili uyarı eklenmez.
- Davet bağlantısı, QR kod, rehberden kişi seçme ve davet düzenleme eklenmez.
- Çalışana ayrı ayrı yetki verilmez; ayrılmış çalışanlar listelenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `pending_invitation_test`: harf ve boşluk farkı eşleşir; başka e-posta kodu alamaz; `take`'ten sonra ikinci `take` boştur
- [ ] `invitation_screen_test`, girişsiz (FR-67):
  - Kod doğrulanmadan telefon ve parola sorulmaz; `REGISTER`'da ikisi, `SET_PASSWORD`'da yalnız "Yeni parola" görünür ve `phone` gönderilmez
  - Kabulden sonra oturum açılır, Takvim gelir (FR-03)
  - Boş ve hatalı alanda istek gitmez; kayıtlı telefon 2. adımda alanın altında yazar (FR-01)
  - `INVALID_CODE` iki adımda da 1. adımı hatalı kod alanıyla gösterir; e-posta silinmez
  - Backend 2. adımda `email` hatası verirse 1. adıma dönülür, yazı alanın altındadır
  - Geri tuşu 2. adımdan 1. adıma döner, yazılan e-posta ve kod kalır; oradan Giriş'e döner
  - Beş ret kodu ve `INVITATION_FULL`, iki adımda da docs/05'teki görünümü açar; "Tamam" ve geri Giriş'e döner, e-posta alanı boş kalır (FR-66, FR-70)
- [ ] `staff_test`: tanınmayan enum değeri ve eksik alan `ServerError`'dur
- [ ] `cards_test`: davet kartında yalnız dokunulan kişide ok vardır
- [ ] `invitation_login_test`, girişe gidip dönme (FR-67):
  - E-posta Giriş'te, kod girişten sonra dolu gelir; adreste kod yoktur. Yanlış paroladan sonraki doğru girişte de böyledir
  - 2. adımda `LOGIN_REQUIRED` alan hesap da girişe gider; girişten sonra kod dolu gelir
  - Başka hesapla girilince o hesabın ilk ekranı açılır; kod sonraki girişlerde de görünmez
  - Kod bir kez dolar; ekran kapanıp açılınca alan boştur
  - Daveti kabul et'ten geri tuşuyla dönünce Giriş'te yazılmış e-posta ve parola değişmez
- [ ] `invitation_screen_test`, oyuncu (FR-67):
  - Adım sayısı, ilerleme çizgisi ve e-posta alanı yoktur; kabulden sonra Giriş ve "Oturumun kapandı. Yeniden giriş yap." görünür
  - Beş engel türü yazısı, simgesi, işletmesi, sahası ve saatiyle sırasını koruyarak listelenir; "Tamam" Hesabım'a döner, rol değişmez
- [ ] `invitation_screen_test`, cevap gelmezse: girişsizde bağlantı ve sunucu hatasından sonra `ALREADY_WORKING` alan yeniden deneme girişle sonuçlanır, parola tutmazsa neden yazar; önceki deneme cevap aldıysa veya yeniden deneme başka kodla reddedilirse giriş denenmez. Oyuncuda 401 Giriş'i açar. İstek sürerken geri tuşu çalışmaz. Kod yeniden doğrulandıysa önceki deneme sayılmaz, giriş denenmez
- [ ] `staff_screen_test`, liste (FR-13, FR-14):
  - Üç davet durumu ve yedi kişi durumu doğru yazı ve tonla çizilir; yalnız bekleyen, kodu gitmeyen ve kilitlenen kişiye dokunulur
  - "1 kişi kabul etti · 29 Aralık'a kadar", "Kimse kabul etmedi · 17 Eylül'de bitti", yıl değişince "3 Ocak 2027'ye kadar"; dolan davette bitiş yazmaz
  - Çalışan yokken başlıkta sayı yoktur ve not görünür; davet yokken "Davetler" yoktur. Boş, yükleniyor ve iki hata durumu docs/05'teki gibidir (FR-64)
  - Ekrana dönünce liste arkada yenilenir
- [ ] `invite_sheet_test`, davet formu (FR-13):
  - İki kişilik istek kırpılmış değerlerle gider; kart listenin başına gelir, şerit çıkmaz
  - Ekran 20'nin tablosundaki her yazı; yalnız harfi farklı e-posta da yinelenmiş sayılır
  - Pencere ilk hatalı alana kayar
  - 10. kişiden sonra "Kişi ekle", tek satırda silme düğmesi yoktur; silinen satırın hatası kalmaz
  - `people[1].email` hatası 2. kişide yazar; `INVITATION_NOT_SENT` pencereyi açık bırakır, yeniden denemede liste istenmez
  - Ekranda karşılığı olmayan alan hatası düğmenin üstünde yazar
  - İki kişiden birine kod gitmeyince pencere kapanır, yalnız o kişi "Kod gitmedi" olur ve "1 kişiye kod gönderilemedi." yazar; önceki davetin gitmeyen kişisi sayılmaz. Yeni kod gidince etiket "Bekliyor"a döner
  - Bağlantı ve sunucu hatasından sonra davet kaydedilmişse ikinci istek gitmez, kaydedilmemişse gider; önceden açılmış, başka kişiye giden veya başka sayıda çalışan arayan davet bu davet sayılmaz
  - Cevabı gelmeyen davetten sonra liste de alınamazsa ikinci davet gönderilmez, hata yazar
- [ ] `staff_screen_test`, kişi ve çalışan:
  - Yeni kodda "Yeni kod gönderildi."; gitmezse şerit, "Kod gitmedi" etiketi, yenilenen liste ve çalışan "Yeniden dene"
  - `INVITATION_CHANGED` yeni kodda ve iptalde pencereyi kapatır, listeyi yeniler, "Davetin durumu değişti." yazar
  - İptal ve çıkarma onaylanmadan istek gitmez; çıkarılan çalışan listeden kalkar (FR-14)
  - Hata alan iptal penceresi "Vazgeç" ile kapanınca liste yenilenir
  - İstek sürerken üç pencere de kapanmaz
- [ ] `invitation_layout_test` ve `staff_layout_test`: iki ekran ve pencereleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 50 karakterlik ad ve 75 karakterlik e-postayla, klavye açıkken ve iki temada taşmaz (FR-65)
- [ ] Telefonda: sahip iki kişiyi bir kişilik davetle çağırır; hesabı olmayan kişi e-postasına gelen kodla katılır ve Takvim'i görür, ikinci kişi "Kontenjan doldu" görür (FR-66)
- [ ] Telefonda: açık ilanı olan oyuncu engeli görür; ilanı kapatınca kabul eder, yeniden giriş yapınca Takvim açılır
- [ ] Telefonda: sahip çalışanı çıkarınca çalışanın telefonunda sıradaki işlem Giriş'i açar (FR-14)

## 10. Çıktılar

- Girişsiz kişi ve oyuncu için Daveti kabul et ekranı
- Davetin girişten sonra kod yeniden yazılmadan sürmesi
- Çalışanlar ekranı: davet formu, kodu gitmeyen kişinin işareti, yeni kod, iptal ve çalışan çıkarma

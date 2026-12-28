# SahaBul: Kimlik Doğrulama ve Yetkilendirme

"FR-NN" [işlevsel gereksinimlere](02-functional-requirements.md), "Kural N" [proje tanımının](01-project-overview.md) 4. bölümüne gönderir. Oturum yöntemi [teknik mimarinin](03-technical-architecture.md) 6. bölümündedir.

## 1. Roller

Her hesabın aynı anda tek rolü vardır (FR-02).

| Rol | Kodda | Nasıl oluşur |
|---|---|---|
| Oyuncu | `PLAYER` | Kayıtta seçilir |
| İşletme sahibi | `OWNER` | Kayıtta seçilir |
| Çalışan | `EMPLOYEE` | Daveti kabul ederek (FR-66, FR-67) |
| Sistem yöneticisi | `ADMIN` | Tek hesaptır; backend'in ilk açılışında oluşur |

Rol yalnız şu durumlarda değişir:

- Oyuncu, çalışan davetini kabul edince çalışan olur (FR-67).
- Kaydını tamamlamamış kişi, çalışan davetini kabul edince çalışan olur (FR-67).
- Önceden oyuncu olan çalışan, işletmeden çıkarılınca yeniden oyuncu olur (FR-14).
- Pasif hesabın sahibi aynı e-postayla yeniden kaydolunca hesap, kayıtta seçtiği rolle (oyuncu veya işletme sahibi) açılır (FR-01).
- Doğrulanmamış hesabın sahibi aynı e-postayla yeniden kaydolup başka rol seçince hesap o rolü alır (FR-01).

Rol değişince hesabın açık oturumları kapanır.

## 2. Hesap durumları

| Durum | Giriş | Nasıl çıkılır |
|---|---|---|
| Doğrulanmamış | Yapamaz | E-posta kodu girilir (FR-04) veya çalışan daveti kabul edilir (FR-67) |
| Aktif | Yapar | |
| Pasif: davetle açılmış, işletmeden çıkarılmış çalışan | Yapamaz | Yeni bir davet kabul edilir (FR-14) veya aynı e-postayla yeniden kaydolunup kod doğrulanır (FR-01) |
| Askıda | Yapamaz | Yönetici yeniden açar (FR-61) |

- Bu durumlardan biri girişi engelliyorsa neden yalnız parola doğruysa söylenir. Parola yanlışsa cevap, e-postanın kayıtlı olup olmadığını belli etmez.
- Giriş kilidi (FR-07) bunun istisnasıdır: kilit yazısı parola yanlışken de çıkar. Yalnız doğru parolada çıksaydı, deneme yapan kişi parolayı bulduğunu anlardı.
- Hem askıda hem doğrulanmamış veya pasif olan hesapta askı söylenir.
- Parola sıfırlamak pasif veya askıdaki hesabı açmaz.
- Kaydını tamamlamamış kişi parola sıfırlayamaz; aynı e-postayla yeniden kaydolur (FR-01).

## 3. Yetki tablosu

"Girişsiz" sütunu, hesabı olsun olmasın o anda oturumu açık olmayan herkesi anlatır. Her rolden kullanıcı parolasını oturumu kapalıyken sıfırlar (FR-05), oturumu açıkken değiştirir (FR-08).

- **✓** yapar
- **Kendi** yalnız kendi kaydında
- **İşletme** yalnız bağlı olduğu işletmede
- **Oturum kapalıyken** bu rolden kullanıcı işlemi oturumu açık değilken yapar
- **—** yapamaz

Sahip ve çalışan sütunları onaylanmış ve sahibi askıda olmayan işletme içindir; diğer durumlar 5. bölümdedir.

### Hesap

| İşlem | FR | Girişsiz | Oyuncu | Sahip | Çalışan | Yönetici |
|---|---|---|---|---|---|---|
| Kaydolma, e-posta doğrulama | FR-01, 02, 04 | ✓ | Oturum kapalıyken | Oturum kapalıyken | Oturum kapalıyken | Oturum kapalıyken |
| Giriş, parola sıfırlama | FR-05, 07 | ✓ | Oturum kapalıyken | Oturum kapalıyken | Oturum kapalıyken | Oturum kapalıyken |
| Çıkış | FR-06 | — | ✓ | ✓ | ✓ | ✓ |
| Ad, telefon ve parola değiştirme | FR-08 | — | Kendi | Kendi | Kendi | Yalnız parola |
| Çalışan davetini kabul etme | FR-66, 67 | ✓ | ✓ | — | — | — |
| Bildirimleri görme | FR-56, 57 | — | Kendi | Kendi | Kendi | — |

### İşletme ve saha

| İşlem | FR | Girişsiz | Oyuncu | Sahip | Çalışan | Yönetici |
|---|---|---|---|---|---|---|
| Saha arama; ayrıntı, fiyat, yorum ve saatleri görme | FR-09, 22, 23, 46 | ✓ | ✓ | ✓ | ✓ | ✓ |
| Favoriler | FR-24 | — | Kendi | — | — | — |
| İşletme başvurusu yapma, reddedileni düzeltip yeniden gönderme | FR-11, 12 | — | — | Kendi | — | — |
| Başvuruyu onaylama veya reddetme | FR-12 | — | — | — | — | ✓ |
| İşletmeleri ve başvuruları listeleme, onaylı işletme arama | FR-75 | — | — | — | — | ✓ |
| İşletme bilgilerini değiştirme | FR-68 | — | — | İşletme | — | — |
| Çalışan davet etme, kişinin davetini iptal etme, çalışan çıkarma | FR-13, 14 | — | — | İşletme | — | — |
| Saha ekleme, yayına alma, yayından kaldırma | FR-15, 21 | — | — | İşletme | — | — |
| Saha bilgisi ve fotoğraf düzenleme | FR-15 | — | — | İşletme | İşletme | — |
| Çalışma saatlerini değiştirme | FR-16, 21 | — | — | İşletme | İşletme | — |
| Fiyat girme ve değiştirme | FR-17, 19 | — | — | İşletme | — | — |
| Raporlar | FR-59, 60 | — | — | İşletme | — | — |

### Rezervasyon ve ödeme

| İşlem | FR | Girişsiz | Oyuncu | Sahip | Çalışan | Yönetici |
|---|---|---|---|---|---|---|
| Saat ayırma ve bırakma, ödeme, ödeme sonucunu sorma | FR-25–29, 32–38 | — | Kendi | — | — | — |
| Kendi rezervasyonlarını ve iadelerini görme | FR-31, 44 | — | Kendi | — | — | — |
| Oyuncu olarak iptal | FR-41 | — | Kendi | — | — | — |
| İşletme takvimini, müşteri adını ve telefonunu görme | FR-30, 69 | — | — | İşletme | İşletme | ✓ |
| Telefon rezervasyonu girme | FR-30 | — | — | İşletme | İşletme | — |
| Saat kapatma ve açma | FR-20, 21 | — | — | İşletme | İşletme | — |
| Gerekçeyle iptal | FR-42, 69 | — | — | İşletme | İşletme | ✓ |

Müşteri adı ve telefonu, uygulamadan rezervasyon yapan oyuncununkini de kapsar.

### Yorum, ilan ve yönetim

| İşlem | FR | Girişsiz | Oyuncu | Sahip | Çalışan | Yönetici |
|---|---|---|---|---|---|---|
| Puan ve yorum yazma | FR-45 | — | Kendi | — | — | — |
| Yoruma cevap yazma | FR-47 | — | ✓ | İşletme | — | — |
| İlanları arama ve görme | FR-50 | — | ✓ | — | — | — |
| Kendi ilanlarını ve isteklerini görme | FR-73 | — | Kendi | — | — | — |
| İlan açma ve kapatma, isteği kabul veya reddetme, kabul edilen oyuncuyu çıkarma | FR-48, 52, 55, 72 | — | Kendi | — | — | — |
| Katılma isteği gönderme | FR-51 | — | ✓ | — | — | — |
| İsteği geri çekme, katılımdan vazgeçme | FR-51, 54 | — | Kendi | — | — | — |
| Yorum ve cevap şikâyet etme | FR-62 | — | ✓ | İşletme | İşletme | — |
| İlan şikâyet etme | FR-62 | — | ✓ | — | — | — |
| Şikâyetleri görme ve reddetme; yorum, cevap veya ilan kaldırma | FR-62, 63 | — | — | — | — | ✓ |
| Kullanıcıları listeleme ve arama, askıya alma ve yeniden açma | FR-61 | — | — | — | — | ✓ |

## 4. Kaydın sahibine bağlı yetkiler

Rol tek başına yetmez; backend şu bağı da kontrol eder:

| Kayıt | Kim işlem yapar |
|---|---|
| İşletme, davet, rapor | İşletmenin sahibi |
| Saha, takvim, işletmedeki rezervasyon | Sahanın işletmesinin sahibi veya o işletmenin çalışanı; işlem ayrımı 3. bölümdedir |
| Ayırma, ödeme, oyuncunun rezervasyonu | Onu yapan oyuncu |
| Değerlendirme | Rezervasyonu yapan oyuncu, Kural 7'ye göre bir kez |
| İşletme adına cevap | Yorumun yapıldığı sahanın sahibi |
| Şikâyet | İçeriği yazan dışındaki yetkili kişi; işletme adına yazılmış cevapta o işletmenin sahibi ve çalışanı da hariç (FR-62) |
| İlan ve ilana gelen istekler | Rezervasyonun sahibi olan oyuncu |
| Katılma isteği | Gönderen oyuncu geri çeker; kendi ilanına istek gönderemez |
| İlan telefonları | Yalnız ilan sahibi ve katılımı süren kabul edilmiş oyuncu, birbirininkini (FR-53) |
| Çalışan daveti | Davetin gönderildiği e-postanın sahibi |
| Profil, favori, bildirim | Hesabın kendisi |

Yönetici, yetkili olduğu işlemlerde bütün işletmelerin kayıtlarına erişir.

## 5. Duruma bağlı yetkiler

| Durum | Etkisi |
|---|---|
| İşletme onaylanmamış veya reddedilmiş | Sahip, "Hesap" tablosundakiler dışında yalnız başvurusunu yönetir; karar beklerken başvuruyu değiştiremez (FR-12) |
| İşletmenin sahibi askıda | Çalışan yalnız takvimi görür ve rezervasyon iptal eder (FR-70) |
| Oyuncu askıda | İlanı kapanır, cevaplanmamış istekleri düşer (FR-71) |
| Saha oyunculara görünmüyor ([koşulu](04-database-design.md#51-pitches-pitch)) | Aramada çıkmaz; ayrıntısı, saatleri ve yorumları açılmaz, 404 döner. Sahanın sahibi ve çalışanı yorumlarını yine görür (Ekran 9). Kesinleşmiş rezervasyonlar ve oyuncu ilanları etkilenmez |

## 6. Backend'de uygulama

Her istekte sırayla:

1. **Oturum:** `auth/` filtresi oturumu, hesap durumunu ve rolü veritabanından okur. Geçersiz oturum anahtarı her adreste 401 alır.
2. **Rol:** Her adresin girişsiz mi, hangi rollere mi açık olduğu tek listede (`auth/AccessRules`) yazar. Listede olmayan adres kimseye açılmaz. Rol, istek gövdesi okunmadan kontrol edilir.
3. **Sahiplik ve durum:** Service, kaydın 4. bölümdeki bağını ve 5. bölümdeki durumu kontrol eder.

Kullanıcı, rol ve bağlı işletme oturumdan alınır; istekte gelen kullanıcı veya rol bilgisi yetki için kullanılmaz.

| Durum | Cevap |
|---|---|
| Oturum yok veya geçersiz | 401 |
| Rolün izni yok | 403 |
| Rolün izni var ama işletmenin 5. bölümdeki durumu engelliyor | 403, kendi hata koduyla |
| Kayıt başkasının ve kişi onu göremez (ör. başka oyuncunun rezervasyonu) | 404; kaydın varlığı belli edilmez |
| Kayıt başkasının ama kişi onu görebilir (ör. başka işletmenin sahası) | 403 |

Girişsiz açık adresler: 3. bölümde "Girişsiz" sütunu ✓ olan işlemler, il ve ilçe listesi, saha fotoğrafları ve `/api/health`.

Uygulama yetkisiz butonu göstermez; bu yalnız kolaylıktır, güvenlik sayılmaz.

## 7. Kabul kriterleri

1. 3. bölümdeki her "—" için istek reddedilir: "Girişsiz" sütununda 401, rol sütunlarında 403. "Oturum kapalıyken" yazan hücreler bu kontrole girmez; bunun yerine her rolden aktif kullanıcının, oturumu kapalıyken parolasını sıfırlayıp yeni parolayla giriş yapabildiği sınanır.
2. A işletmesinin sahibi ve çalışanı, B işletmesinin sahasını, takvimini ve rezervasyonunu değiştiremez.
3. Oyuncu, başka oyuncunun rezervasyonunu isteyince 404 alır.
4. Çalışan çıkarılınca veya hesap askıya alınınca eski oturumla gelen ilk istek 401 alır.
5. 3 kişilik davetin son yeri için iki kabul isteği aynı anda gelirse backend'in ilk işlediği kabul edilir; diğeri "Kontenjan doldu" cevabını alır ve rolü değişmez.
6. Gelecek rezervasyonu olan oyuncu daveti kabul edemez ve rolü değişmez.
7. Davetle açılan hesap çıkarılınca giriş yapamaz; önceden oyuncu olan hesap çıkarılınca oyuncu olarak girer.
8. Sahibi askıdaki işletmenin çalışanı takvimi görür ve iptal eder, telefon rezervasyonu giremez.
9. Onaylanmamış işletmenin sahibi saha ekleyemez ve çalışan davet edemez.
10. Yönetici hesabı askıya alınamaz ve kullanıcı listesinde dönmez.
11. Pasif hesabın sahibi aynı e-postayla oyuncu olarak kaydolunca kod doğrulanana kadar giriş yapamaz. Doğrulayınca aynı hesap oyuncu rolüyle ve yeni parolayla açılır, çalışanken yaptığı işlemlerin kayıtları durur. Yeniden çalışan olup çıkarılırsa pasif olmaz, oyuncuya döner.
12. Pasif hesabın sahibi kayıtta "işletme sahibi" seçerse aynı hesap sahip rolüyle açılır ve yalnız başvurusunu yönetebilir. Askıdaki hesap yeniden kaydolarak açılamaz.
13. İlandan çıkarılan oyuncu ve ilan sahibi birbirinin telefonunu artık göremez.
14. Karar bekleyen başvuruyu değiştirme isteği reddedilir ve başvurunun bilgileri aynı kalır.

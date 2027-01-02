---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [rezervasyon, yorum, ilan, mobil]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
tarih: 2026-12-31
karar_veren: kullanici
yetkili_kaynak: docs/prompts/23-booking-screens.md
---

# Rezervasyon, yorum ve ilan ekranlarının kod yazılırken netleşen ayrıntıları

> Yarım veya çelişkili cevapta ekran hata gösterir, seçim çubuğunda sığmayan tutar alta geçer, benzer pencere ve kartlar ortaktır.

## Karar
Ayrıntı [23](../../docs/prompts/23-booking-screens.md), [25](../../docs/prompts/25-review-screens.md), [28](../../docs/prompts/28-ad-list-screens.md) ve [29](../../docs/prompts/29-ad-detail-screen.md) numaralı prompt'lardadır.

**Rezervasyon (23)**
- Cevap kendi içinde tutmuyorsa sunucu hatası sayılır. Örnek: rezervasyon iptal edilmiş görünüyor ama iptal bilgisi yok.
- Bulunamayan veya kişinin göremeyeceği rezervasyonda özel yazı yoktur, genel hata görünümü çıkar. Kullanıcı 2027-01-02'de değiştirmemeyi seçti.
- Başvuruyu reddetme ile rezervasyon iptali aynı gerekçe penceresini kullanır ([13](../../docs/prompts/13-business-screens.md)).

**Yorum ve değerlendirme (25)**
- Saha sayfası, Saha yorumları ve Rezervasyon ayrıntısı aynı yorum kartını kullanır. "Saha şu an yayında değil" görünümü de ortaktır.
- Cevap yazma ve değerlendirme pencereleri 07'deki ortak form kodunu kullanır.

**İlanlar ve ilan açma (28)**
- İşletme formu, saha filtresi ve ilan filtresi aynı il ve ilçe pencerelerini kullanır.
- İlan ve istek kartının düzeni ortaktır; istek kartında sığmayan durum etiketi alta geçer.
- İlan formu 07'deki ortak form kodunu kullanır.

**İlan ayrıntısı (29)**
- Seçim çubuğunda tutar satıra sığmazsa alta geçer ([docs/05](../../docs/05-ui-ux-guidelines.md)); Saha sayfası ve Ödeme'deki çubuk için de geçerlidir.
- İlan sahibine istek listesi gelmezse veya bir isteğin satırı ilanda yoksa sunucu hatası gösterilir.
- Numarayı arama işlevi Rezervasyon ayrıntısıyla ortaktır.

## Bağlam
Kararları agent kod yazarken verdi ve her prompt'un sonunda bildirdi. Kullanıcı hepsini 31 Aralık'ta özet olarak görüp onayladı. 29'da kullanıcının ayrıca verdiği karar: [[2026-12-30-ilan-sahibi-numaraya-dokunarak-arar]].

## Gerekçe
- Eksik cevap yarım bir ekran olarak çizilmez.
- Büyük yazıda 8 haneli ücret, çubuğu ekranın yarısından fazlasına yayıyordu.
- Aynı işi yapan pencere, kart ve kod tek yerde durur.

## Vazgeçilen seçenekler
- **Bulunamayan rezervasyona özel yazı:** Kod ve yeni APK gerektirirdi.
- Diğerlerinde ayrı bir seçenek konuşulmadı.

## Sonuçlar
- 23, 25, 28 ve 29 ile ortak parçaların yazıldığı 05, 07, 13 ve 20 numaralı prompt'lar kodla eşitlendi.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — 23'ün prompt yazılırken verilen kararları
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — 25, 28 ve 29'un prompt yazılırken verilen kararları
- [[2026-12-30-ilan-sahibi-numaraya-dokunarak-arar]] — aynı ekranda kullanıcının seçtiği arama yolu
- [[2026-12-30-oyuncu-ekranlari-kod-ayrintilari]] — önceki oyuncu ekranlarının kod ayrıntıları
- [[2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari]] — aynı oturumun sonraki ekranları
- [[acik-kararlar]] — bulunamayan rezervasyon sorusunun kapandığı liste

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-30 19:05 — 23'ün kararları
- Aynı oturum, 2026-12-30 21:11 — 25'in kararları
- Aynı oturum, 2026-12-30 21:48 — 28'in kararları
- Aynı oturum, 2026-12-30 22:20 — 29'un kararları
- Aynı oturum, 2026-12-31 — özetin onayı
- Aynı oturum, 2027-01-02 11:04 — bulunamayan rezervasyon kararı

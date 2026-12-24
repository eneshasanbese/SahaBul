---
tur: kaynak
durum: tamamlandi
guncelleme: 2026-12-24
tags: [pdd, arayuz]
kaynak:
  - wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl
oturum: 1fe9ef95-7618-4b21-bf71-33dcb2a0e007
ajan: claude-code
---

# Saha gezme ekranları oturumu

> 2. parça (Saha arama, Saha sayfası, Saha yorumları) çizilip arayüz dokümanına yazıldı; "her bilgisayarda aynı sonuç" hedefiyle simge, yazım biçimi, arama ve bağlantı hatası kuralları eklendi.

## Amaç
[Arayüz dokümanında](../../../docs/05-ui-ux-guidelines.md) kalınan yeri bulmak; 2. parçayı iki temada çizip onaydan sonra yazmak.

## Ne yapıldı
- 2. parça iki temada çizildi. Kullanıcı girişsiz kişiye alt menü istedi, diğer önerileri kabul etti; fotoğrafsız sahanın çizimi onun isteğiyle düzeltildi. Ekran 7–9 ile yeni ortak bileşenler arayüz dokümanına yazıldı.
- [Gereksinimlerde](../../../docs/02-functional-requirements.md) FR-22, FR-24, FR-46 ve FR-62 değişti. [Yetki tablosuna](../../../docs/06-authentication-authorization.md) şikâyet satırı, [mimariye](../../../docs/03-technical-architecture.md) `flutter_svg` ve `mobile/assets/icons/` eklendi.
- Kullanıcı kuralların 1. parçadaki gibi adım adım yazılıp yazılmadığını sordu. Agent kalıp dışında kalan tarifleri ortak bileşenlere taşıdı, çizimle uyuşmayan ölçüleri düzeltti ve dokümanda yazmayan altı konu buldu.
- Simge adları Lucide'in güncel listesinde ve `lucide_icons_flutter` 4.0.5'te (Lucide 1.81.0) tek tek doğrulandı. Paketin içi dolu simge çizemediği bu sırada görüldü.
- Şerit, liste devamı ve il, ilçe, tarih, saat seçim pencereleri 13 telefonla ayrıca çizildi ve onaylandı.
- Her yazımdan sonra gereksinim kapsama kontrolü çalıştı: 74 gereksinimin hepsi bir ekrana bağlı.
- Commit yapılmadı. Kayıt oturum sürerken alındı; wiki'ye işlemenin başına kadar olan kısmı içerir.

## Önemli prompt'lar ve sonuçları
| İstenen | Çıkan | Yapılan düzeltme |
|---|---|---|
| "docs/05 için nerede kaldık", ekranları iki temada çiz | 2. parçanın çizimi ve altı öneri | Kullanıcı önerileri kabul etti, girişsiz kişiye alt menü istedi |
| Fotoğrafsız sahanın altı telefonun kenarına yapışık | Sayfa yarıda kesilmişti | Bütün sayfa olarak çizildi, altta boşluk kaldı |
| Kurallar 1. parçadaki gibi adım adım mı yazıldı; hedef her bilgisayarda aynı sonuç | Kalıp dışı tarifler ve altı belirsiz konu | Tarifler ortak bileşenlere taşındı; simge, yazım biçimi, arama ve küçük ayrıntılar yazıldı |
| "şerit ve il seçimini önce çiz" | 13 telefon ve çizerken çıkan beş öneri | Pencere açıkken hata pencerenin içinde yazar; ana düğme beklerken işaret döner |
| Dolu simgeler için A mı B mi | Lucide paketi dolu simge çizemiyor | `flutter_svg` seçildi |

## Kararlar
- [[2026-12-24-saha-gezme-ekranlari-kurallari]]
- [[2026-12-24-simge-tablosu-ve-yazim-bicimleri]]
- [[2026-12-24-dolu-simgeler-flutter-svg]]
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]]
- [[2026-12-24-baglanti-hatasi-ve-secim-pencereleri]]

Kullanıcı ayrıntı ekranlarında alt menünün neden olmadığını ve uzun çizimlerin kaydırılıp kaydırılmadığını sordu. Cevaplar mevcut kurallardaydı, değişiklik olmadı.

## Sorunlar
- Onaydan sonraki iş yaklaşık 20 dakika sürdü; kullanıcı neyle uğraşıldığını sordu: [[uzun-iste-kapsam-onceden-soylenir]].

## Açık konular
- Parça 3–5, ekranlar arası geçiş şeması, küçük telefon ve tablet düzeni.
- Bu oturumda çıkan sorular [[acik-kararlar]] sayfasında: ödeme bekleyen saati varken yeni saat seçmek, sunucu hatası ve oturum düşmesindeki yazılar, bildirim metinleri, Neon'da Türkçe sıralama.

## Bağlantılar
- [[arayuz]] — bu oturumun kararlarının toplandığı konu
- [[2026-12-24-arayuz-tasarimi-oturumu]] — önceki oturum, 1. parça

## Kaynaklar
- Oturum `1fe9ef95-7618-4b21-bf71-33dcb2a0e007`, 2026-12-24 17:52 – 19:58

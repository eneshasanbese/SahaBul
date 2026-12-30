---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [backend, mobil, yayinlama]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-3.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Teknik altyapı ayrıntıları

> Docker imajı hızlı açılacak biçimde kurulur, adlar Türkçe harf sırasıyla sıralanır, yetki tek listede durur.

## Karar
Ayrıntı [mimaride](../../docs/03-technical-architecture.md) ve 00–05, 08, 10 numaralı prompt'lardadır.

- **Kurulum:** Yerel veritabanı portu 5433, Android kimliği `com.sahabul`.
- **Ek paketler:** `firebase_core`, `flutter_localizations`, Thumbnailator.
- **Türkçe sıralama:** Ad alanları PostgreSQL'in `tr-x-icu` harf sırasını kullanır.
- **Yetki:** Her adresin kime açık olduğu tek listededir; listede olmayan adres kimseye açılmaz.
- **Docker imajı** sınıf arşivini derlenirken üretir.
- **Mobil bağlantı:** 15 saniyede kurulamazsa bağlantı hatası çıkar. JSON olmayan cevap sunucu hatasıdır.
- **Mobil görünüm:** Dönülen ekran bırakıldığı gibi durur, bilgiler arkada yenilenir. İstek sürerken pencere kapanmaz. Hatalı alanın değeri değişince hata yazısı kalkar.
- **Android yedeği** kapalıdır.
- **Bildirim,** kişinin oturumu açık olan bütün telefonlarına gider; eski bildirimler silinmez. Firebase ayarı boşsa backend çalışır, bozuksa açılmaz.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde "onaylanmış sayarak yazayım mı?" sorusuna "yaz" diyerek topluca onayladı.

## Gerekçe
- 5432 portunu kullanıcının bilgisayarındaki kurulu PostgreSQL kullanıyor.
- Render'ın ücretsiz planı 0,1 işlemci verir. Aynı sınırla ölçülen açılış düz imajda 136, sınıf arşiviyle 51 saniye sürdü; uygulama cevabı en çok 3 dakika bekler.
- Yedekten dönen güvenli depo kayıtları çözülemez.
- Tek liste sayesinde bir test, yetkisi unutulan adresi bulur.

## Vazgeçilen seçenekler
- **Düz Docker imajı:** Uygulama büyüdükçe açılışı 3 dakikaya dayanabilirdi.

## Sonuçlar
- `com.sahabul` uygulama yayınlandıktan sonra değiştirilemez.
- Türkçe sıralama yerel PostgreSQL'de çalıştı, Neon'da denenmedi: [[acik-kararlar]].

## Bağlantılar
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — işlemci sınırının kaynağı
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]] — Türkçe harf sırasını isteyen karar
- [[2026-12-18-firebase-yalniz-bildirim]] — bildirimin gönderilme yolu
- [[2026-12-26-sunucu-hatasi-ve-oturum-dusmesi]] — 3 dakikalık bekleme ve hata yazıları
- [[acik-kararlar]] — yayında denenecekler
- [[turkce-dil-ayari-kutuphaneyi-bozar]] — bildirim gönderirken çıkan sorun
- [[2026-12-27-telefon-bildirimi-ve-apk-ayrintilari]] — yeni telefon anahtarı ve APK
- [[2026-12-29-mobil-altyapi-ve-form-ayrintilari]] — kod yazılırken eklenen mobil ayrıntılar
- [[2026-12-29-uygulama-ek-ayarsiz-canli-adrese-baglanir]] — backend adresinin varsayılanı

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 12:48 — kurulum ve paketler
- Aynı oturum, 2026-12-26 13:04 ve 13:14 — harf sırası, yetki listesi
- Aynı oturum, 2026-12-26 13:23 — açılış ölçümü
- Aynı oturum, 2026-12-26 13:35 ve 13:43 — mobil altyapı ve bileşenler
- Aynı oturum, 2026-12-26 14:34 ve 15:44 — bildirim, Thumbnailator
- Aynı oturum, 2026-12-26 18:25 ve 18:28 — toplu onay

---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [hesap, backend, mobil]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-3.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Hesap ve oturum ayrıntıları

> Kod parolayla birlikte doğrulanır, parola en çok 72 bayttır, bağlantı yokken çıkış yapılmaz.

## Karar
Ayrıntı [mimarinin](../../docs/03-technical-architecture.md) 6. bölümünde, [FR-01–08](../../docs/02-functional-requirements.md)'de, [06](../../docs/prompts/06-account-api.md) ve [07](../../docs/prompts/07-account-screens.md) numaralı prompt'lardadır.

- **Kayıt kodu,** kayıttaki parolayla birlikte doğrulanır.
- **60 saniye dolmadan yeniden kayıt:** Bilgiler güncellenir, eldeki kod geçerli kalır, yeni e-posta gitmez.
- **Parola** en çok 72 bayttır.
- **Hesabım'dan parola değiştirmek** diğer oturumları kapatmaz; parola sıfırlamak kapatır.
- **Oturumu kapanan kişi** girişsiz açık sayfalarda da Giriş ekranına gider.
- **Oturumun son kullanım zamanı** en çok saatte bir yazılır.
- **Çıkışta bağlantı yoksa** oturum telefondan silinmez, "Bağlantı kurulamadı." yazar.
- **Adımlı formda geri tuşu** önceki adımı açar, yazılanlar kalır.
- **İlk yönetici** ayarları boşsa oluşturulmaz, kurallara uymuyorsa backend açılmaz.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde "onaylanmış sayarak yazayım mı?" sorusuna "yaz" diyerek topluca onayladı.

## Gerekçe
- Kod parolasız doğrulansaydı, kod beklenirken aynı e-postayla kaydolan birinin parolası hesapta kalabilirdi.
- BCrypt 72 bayttan uzununu işlemez.
- Bağlantı yokken telefondan silinen oturum backend'de açık kalırdı.
- Son kullanım zamanının seyrek yazılması, veritabanına her istekte yazmayı önler.

## Vazgeçilen seçenekler
- **Yeni kod için ayrı adres:** 06'da yazılmıştı; uygulama aynı kayıt isteğini yeniden gönderdiği için 07'de kaldırıldı.

## Sonuçlar
- [[2026-12-23-tamamlanmamis-kayit]] sayfasında kabul edilmiş küçük risk kapandı.
- 30 günlük oturum en çok bir saat erken dolabilir.

## Bağlantılar
- [[2026-12-23-tamamlanmamis-kayit]] — yeniden kayıt kuralı ve kapanan risk
- [[2026-12-19-veritabaninda-oturum-kaydi]] — oturumun saklanması
- [[2026-12-24-hesap-ekranlari-kurallari]] — ekranların önceki kuralları
- [[2026-12-26-giris-engeli-yazilari]] — girişi engellenen kişinin gördüğü yazılar
- [[2026-12-26-sunucu-hatasi-ve-oturum-dusmesi]] — oturum düşünce açılan ekran
- [[2026-12-29-mobil-altyapi-ve-form-ayrintilari]] — formların gönderilmesi

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 13:14 — kapanan oturum ve son kullanım zamanı
- Aynı oturum, 2026-12-26 14:06 — kayıt, parola ve ilk yönetici
- Aynı oturum, 2026-12-26 14:19 — geri tuşu, çıkış, kaldırılan adres
- Aynı oturum, 2026-12-26 18:25 ve 18:28 — toplu onay

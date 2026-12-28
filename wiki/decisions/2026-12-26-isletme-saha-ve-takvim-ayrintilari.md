---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [isletme, takvim, backend]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-3.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# İşletme, saha ve takvim ayrıntıları

> Saat en çok 14 gün sonrası için kapatılır, kapak fotoğrafı başa geçer, fotoğrafın çekim yeri silinir.

## Karar
Ayrıntı [FR-20](../../docs/02-functional-requirements.md)'de, [mimarinin](../../docs/03-technical-architecture.md) 9. bölümünde, [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 16, 17 ve 19'da ve 09, 10, 12 numaralı prompt'lardadır.

- **İl ve ilçeler** tek istekte gelir.
- **Askıdaki sahibin bekleyen başvurusu** listede kalır, yönetici sonuçlandırabilir.
- **Sonuçlanmış başvuruya** yeniden karar verilirse liste yenilenir ve "Bu başvuru zaten sonuçlanmış." yazar.
- **Fotoğraf:** Kapak yapılan başa geçer, diğerlerinin sırası değişmez. Çekim yeri ve telefon bilgisi saklanmaz.
- **Saat kapatma** en çok 14 gün sonrası için yapılır. Aralıkta zaten kapalı saat varsa işlem kabul edilir, o saatte ilk kapatanın adı kalır.
- **Hata yazıları:** İşletme adı, vergi numarası, saha adı, fiyat ve müşteri adı sınırları ile ekran açıkken başlayan saat için yazılar eklendi.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde "onaylanmış sayarak yazayım mı?" sorusuna "yaz" diyerek topluca onayladı.

## Gerekçe
- İl ve ilçe listesi yaklaşık 31 KB'tır; ilçe seçerken yeniden beklenmez.
- Takvim 14 günden ilerisini göstermez.
- Fotoğraf zaten yeniden kaydedildiği için içindeki konum bilgisi taşınmaz.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Yayında olmayan sahanın fotoğrafı, adresini bilen kişiye açık kalır; [yetki dokümanı](../../docs/06-authentication-authorization.md) saha fotoğraflarını girişsiz açık tutar.
- Aynı gün verilen iki kural ayrı sayfadadır: [[2026-12-26-calisma-saati-gecis-gunu]], [[2026-12-26-yayinda-olmayan-sahaya-telefon-rezervasyonu]].

## Bağlantılar
- [[2026-12-25-isletme-ekranlari-kurallari]] — ekranların önceki kuralları
- [[2026-12-19-fotograflar-veritabaninda]] — fotoğrafın saklandığı yer
- [[2026-12-18-rezervasyon-14-gun-siniri]] — kapatmanın bağlandığı sınır
- [[2026-12-26-calisma-saati-gecis-gunu]] — çalışma saati değişikliği
- [[2026-12-26-yayinda-olmayan-sahaya-telefon-rezervasyonu]] — telefon rezervasyonunun şartı
- [[2026-12-26-saha-saatleri-ve-takvim-ekrani-ayrintilari]] — takvimin ekran tarafı
- [[2026-12-27-isletme-ve-saha-ekranlari-ayrintilari]] — işletme ve sahanın ekran tarafı

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 15:08 — il ve ilçe listesi, başvuru
- Aynı oturum, 2026-12-26 15:44 — fotoğraf ve saha
- Aynı oturum, 2026-12-26 16:23 — saat kapatma
- Aynı oturum, 2026-12-26 18:25 ve 18:28 — toplu onay

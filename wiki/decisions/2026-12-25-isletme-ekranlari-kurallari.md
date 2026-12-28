---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [arayuz, isletme, saha, rapor]
kaynak:
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-25.jsonl
tarih: 2026-12-25
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# İşletme ekranlarının kuralları

> Bekleyen başvuru değiştirilemez, yeni saha yayında başlamaz, saatler toplu kapatılır, takvimde 30 gün geriye gidilir, raporda yalnız başlamış saatler sayılır.

## Karar
Ayrıntı [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 8. bölümünde; kurallar [FR-11, 12, 15, 16, 20, 30, 59 ve 60](../../docs/02-functional-requirements.md)'ta.

- **Girişten sonra** sahip ve çalışana Takvim, onaylanmamış sahibe İşletmem açılır.
- **Başvuru:** Yöneticinin kararını bekleyen başvuru değiştirilemez; reddedilen düzeltilip yeniden gönderilir.
- **İşletme telefonu** yazılırken +90 görünmez; kişi telefonunda görünür.
- **Yeni saha** yayında başlamaz, sahip yayına alır.
- **Saat kapatma:** Art arda saatler tek seferde kapatılır; biri doluysa hiçbiri kapanmaz. Açma tek tek yapılır.
- **Telefon rezervasyonu,** fiyatı eksik sahaya girilemez.
- **Takvim:** 30 gün geriye gidilir; başlamış saatte değişiklik yapılamaz.
- **Raporlar:** Yalnız başlamış saatler sayılır; bütün sahalar birlikte seçilebilir.
- **İleri tarihli çalışma saati kutusu,** yalnız ileri tarihli saatler bugünkünden farklıysa görünür.

## Bağlam
4. parça depo dışında yazıldı ve dört doküman olarak geldi. Agent dokümanlardaki yeni kuralları listeledi; kullanıcı hepsini kendisinin verdiğini doğruladı. Son madde dokümanlar okunurken bulundu: geri alınan değişikliğin kaydı silinmediği için kutu ekranda kalabilirdi. Agent önerdi, kullanıcı kabul etti.

## Gerekçe
Kullanıcı gerekçe belirtmedi. Dokümanı yazan oturumun kaydı bu bilgisayarda yok.

## Vazgeçilen seçenekler
O oturumda konuşulan seçenekler bilinmiyor.

## Sonuçlar
- Backend de değişti: [veritabanı tasarımında](../../docs/04-database-design.md) yeni sahanın yayın durumu, oyuncu sayısı sınırı ve kapak fotoğrafı; [yetki dokümanında](../../docs/06-authentication-authorization.md) bekleyen başvuru için kabul kriteri yazıldı.
- [[acik-kararlar]] sayfasındaki üç soru kapandı veya daraldı: bekleyen başvuru, takvimde geçmiş günler, girişten sonra açılan ekran.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan sorular
- [[2026-12-24-arayuz-parca-parca-cizimle]] — parçaların süreci
- [[2026-12-19-onay-oncesi-ve-sonrasi-sahip]] — başvurunun önceki kuralı
- [[2026-12-19-telefon-bicimi]] — işletme telefonunun biçimi
- [[2026-12-19-saha-ve-sikayet-yetkileri]] — sahayı kimin yayına aldığı
- [[2026-12-18-dolu-saat-kapatilamaz]] — toplu kapatmanın bağlı olduğu çakışma kuralı
- [[2026-12-20-calisma-saati-gecmisi]] — ileri tarihli çalışma saatleri ve rapor
- [[2026-12-26-kucuk-telefon-ve-tablet]] — Raporlar'daki tarih yazımı
- [[2026-12-26-yayinda-olmayan-sahaya-telefon-rezervasyonu]] — telefon rezervasyonuna eklenen şart
- [[2026-12-26-isletme-saha-ve-takvim-ayrintilari]] — sonradan eklenen ayrıntılar
- [[2026-12-26-calisma-saatleri-secilen-tarihe-gore]] — listenin gösterdiği tarih
- [[2026-12-26-saha-saatleri-ve-takvim-ekrani-ayrintilari]] — saat, fiyat ve takvim ekranı
- [[2026-12-27-isletme-ve-saha-ekranlari-ayrintilari]] — işletme ve saha ekranları
- [[2026-12-27-rapor-ayrintilari]] — raporun sonradan eklenen ayrıntıları

## Kaynaklar
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-25 21:22 — kararların ve kutu önerisinin listelenmesi
- Aynı oturum, 2026-12-25 21:28 — "evet, kararlar benim, Ekran 19 önerini de kabul ediyorum"

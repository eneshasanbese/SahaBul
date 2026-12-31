---
tur: karar
durum: aktif
guncelleme: 2026-12-31
tags: [sikayet, rapor, bildirim, mobil]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-4.jsonl
tarih: 2026-12-31
karar_veren: kullanici
yetkili_kaynak: docs/prompts/35-complaint-screens.md
---

# Şikâyet, rapor ve bildirim ekranlarının kod yazılırken netleşen ayrıntıları

> Yarım cevapta ekran hata gösterir, sonucu belirsiz kalan ret listeyi yeniler, dar ekranda sığmayan yazı kesilmez.

## Karar
Ayrıntı [35](../../docs/prompts/35-complaint-screens.md), [37](../../docs/prompts/37-report-screen.md) ve [38](../../docs/prompts/38-notification-screen.md) numaralı prompt'larda, başlık kuralı [arayüz dokümanındadır](../../docs/05-ui-ux-guidelines.md).

**Şikâyet (35)**
- Ret hata alır, sonra kaldırmadan vazgeçilirse liste ve menüdeki sayı yine yenilenir.
- Şikâyetin sonucu gelip tarihi gelmezse ekran sunucu hatası gösterir.
- İlanlar ekranı ve şikâyet ayrıntısı aynı ilan kartını kullanır.

**Raporlar (37)**
- Dar ekranda ve büyük yazıda gün adı kesilmez, sütununa sığacak kadar küçülür.
- Bir saatin satırında yedi günün hepsi yoksa ekran sunucu hatası gösterir.

**Bildirimler (38)**
- Ana başlığın sağındaki bağlantı sığmazsa başlığın altına geçer. Kural bütün ana başlıklar için geçerlidir.
- Ekran okuyucu gün başlığını altındaki karttan ayrı okur.

## Bağlam
Kararları agent kod yazarken verdi ve her prompt'un sonunda bildirdi. Kullanıcı hepsini 31 Aralık'ta özet olarak görüp onayladı.

## Gerekçe
- Ret isteği hata alsa da backend'de kaydolmuş olabilir.
- 320 genişlikte ve büyük yazıda "Cum" tablodaki sütununa sığmayıp kesiliyordu.
- Testte ekran okuyucunun "Bugün" ile altındaki kartı tek düğme gibi okuduğu görüldü.
- Eksik cevap ve ortak ilan kartı için raporda ayrıca gerekçe yazılmadı.

## Vazgeçilen seçenekler
Raporlarda başka seçenek sunulmadı.

## Sonuçlar
- Üç prompt kodla eşitlendi. Kullanıcı 35, 37 ve 38'e kendi eklemelerini yaptı; hepsi kodda ve testlerde zaten vardı.
- 24 ekranın hepsi yazıldı.
- Üçü de canlıda hesapla ve telefonda denenmedi: [[acik-kararlar]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-27-kullanici-ve-sikayet-ayrintilari]] — 35'in prompt yazılırken verilen kararları
- [[2026-12-27-rapor-ayrintilari]] — 37'nin prompt yazılırken verilen kararları
- [[2026-12-27-telefon-bildirimi-ve-apk-ayrintilari]] — 38'in prompt yazılırken verilen kararları
- [[2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari]] — aynı oturumun önceki ekranları
- [[acik-kararlar]] — telefonda denenecekler

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-31 19:29 — 35'in kararları
- Aynı oturum, 2026-12-31 20:16 — 37'nin kararları
- Aynı oturum, 2026-12-31 20:52 — 38'in kararları
- Aynı oturum, 2026-12-31 21:07 — özetin onayı

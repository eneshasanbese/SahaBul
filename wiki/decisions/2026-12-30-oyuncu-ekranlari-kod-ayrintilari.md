---
tur: karar
durum: aktif
guncelleme: 2026-12-30
tags: [arama, odeme, mobil]
kaynak:
  - wiki/raw/sessions/cade9c1d-c0db-4df9-9ae8-5a7c838e5243.2026-12-30.jsonl
tarih: 2026-12-30
karar_veren: kullanici
yetkili_kaynak: docs/prompts/22-payment-screen.md
---

# Oyuncu ekranlarının kod yazılırken netleşen ayrıntıları

> Bozuk tarihle gelen saat seçilmez, silinmekte olan favori gizli kalır, geri sayım tam bitiş anına kadar sürer.

## Karar
Ayrıntı [20](../../docs/prompts/20-search-screen.md), [21](../../docs/prompts/21-pitch-screen.md) ve [22](../../docs/prompts/22-payment-screen.md) numaralı prompt'lardadır.

**Saha arama (20)**
- Silinmesi süren favori, listenin ortak kodunda gizlenir.
- Kısa ekran düzeni ortak bir parçadır; Takvim ve Ödeme de onu kullanır.

**Saha sayfası (21)**
- Adresteki tarih bozuksa saat de yok sayılır.
- Favoriye ekleme başarısız olurken kalbe yeniden dokunulup vazgeçildiyse hata gösterilmez.
- Tek fotoğrafta da bir nokta görünür.
- Fotoğraf durum çubuğunun arkasına uzanır.

**Ödeme (22)**
- Dolu kart alanına araya yazılan rakam yok sayılır.
- Geri sayım saniyeye yuvarlanmaz, tam bitiş anına kadar sürer.
- Ödeme sürerken CVV'nin göz simgesi de kapalıdır.
- Kısa ekranda ve klavye açıkken üstteki test uyarısı kendi içinde kayar.

## Bağlam
Kararları agent kod yazarken verdi ve her prompt'un sonunda bildirdi. Kullanıcı hepsini özet olarak görüp onayladı.

## Gerekçe
- Bozuk tarihte bugün açılır; saat tutulsaydı bugünün aynı saati yanlışlıkla seçilirdi.
- Art arda iki kalbe dokununca, silinemeyen kart geri gelmeyebiliyordu.
- Kart alanında fazla rakam kabul edilseydi numaranın son hanesi fark edilmeden silinirdi.
- Saniyeye yuvarlanınca ekran bir saniye erken doluyordu.

## Vazgeçilen seçenekler
- **Geri sayımı kalan tam saniyeyle başlatmak:** 22 böyle yazıyordu; açılışta 4:59 görünüyordu.

## Sonuçlar
- 20, 21 ve 22 numaralı prompt'lar kodla eşitlendi; 05 ve 07'ye ortak parçalara eklenenler yazıldı.
- Tek fotoğraftaki nokta [docs/05'teki](../../docs/05-ui-ux-guidelines.md) "Fotoğraf alanı" satırına eklendi.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — aynı ekranların prompt yazılırken verilen kararları
- [[2026-12-30-isletme-ekranlari-kod-ayrintilari]] — aynı oturumun işletme ekranları
- [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]] — sonraki oyuncu ekranlarının kod ayrıntıları

## Kaynaklar
- Oturum `cade9c1d-c0db-4df9-9ae8-5a7c838e5243`, 2026-12-30 15:56 — 20'nin kararları
- Aynı oturum, 2026-12-30 16:29 — 21'in kararları
- Aynı oturum, 2026-12-30 17:26 — 22'nin kararları
- Aynı oturum, 2026-12-30 17:36 — özetin onayı

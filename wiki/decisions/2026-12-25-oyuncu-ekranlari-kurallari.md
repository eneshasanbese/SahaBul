---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [arayuz, ilan, odeme]
kaynak:
  - wiki/raw/sessions/527dc4e5-6792-4ec0-8398-e9c120975cb4.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.jsonl
tarih: 2026-12-25
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Oyuncu ekranlarının kuralları

> İlanda en çok 5 satır, satırda 1–10 kişi olur; ücret 0 TL olabilir, ilanı açanın adı herkese görünür, test kartları ödeme ekranından açılır.

## Karar
Ayrıntı [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 7. bölümünde; kurallar [FR-40, FR-48, FR-49 ve FR-53](../../docs/02-functional-requirements.md)'te.

- **İlan sınırı:** Bir ilanda en çok 5 satır, bir satırda 1–10 kişi.
- **Ücret:** 0 TL olabilir; tutar yerine "Ücretsiz" yazar.
- **İlanı açanın adı soyadı** ilanı gören herkese görünür. Telefon yine yalnız kabulden sonra görünür.
- **Test kartları** ödeme ekranındaki bağlantıdan açılan listede sonuçlarıyla yazar; dokununca numara kart alanına yazılır.
- **Sahibi askıya alındığı için kapanan ilanda** "Hesabın askıya alındığı için ilan kapandı." yazar.

## Bağlam
Agent 3. parçayı çizerken dokümanda karşılığı olmayan altı konuyu sordu; ödemeyle ilgili ikisi [[2026-12-25-odemeden-cikinca-saat-bosalir]] sayfasında. Kararlar dokümana yazılmış olarak geldi; kullanıcı 2026-12-25'te kendisinin verdiğini doğruladı. Askı yazısı dokümanlar karşılaştırılırken eksik bulundu; agent önerdi, kullanıcı kabul etti.

## Gerekçe
Kullanıcı gerekçe belirtmedi.
- Askı yazısı: ilanın diğer kapanma nedenlerinin hepsinde yazı vardı, yalnız bu eksikti.

## Vazgeçilen seçenekler
- **İlanı açanın adını gizlemek veya kısaltmak** ("Emre A." gibi).
- **Test kartlarını yalnız dokümanda tutmak.**

## Sonuçlar
- [Veritabanı tasarımında](../../docs/04-database-design.md) kişi sayısının ve ücretin sınırları yazıldı.
- Simge tablosuna `plus`, `timer`, `timer-off` ve `triangle-alert` eklendi; dördü de Lucide 1.81.0'da ve indirilmiş `lucide_icons_flutter` paketinde doğrulandı.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-25-odemeden-cikinca-saat-bosalir]] — aynı parçadaki ödeme kararları
- [[2026-12-18-oyuncu-ilani-kurallari]] — ilanın önceki kuralları
- [[2026-12-19-kendi-test-odeme-modulumuz]] — test kartlarını tanımlayan modül
- [[2026-12-19-askiya-almanin-etkileri]] — askıda kapanan ilan
- [[2026-12-24-arayuz-parca-parca-cizimle]] — kuralların çıktığı çizim ve onay süreci
- [[2026-12-24-simge-tablosu-ve-yazim-bicimleri]] — yeni simgelerin eklendiği tablo
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — ödeme ekranının sonraki ayrıntıları
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — ilan ekranlarının sonraki ayrıntıları

## Kaynaklar
- Oturum `527dc4e5-6792-4ec0-8398-e9c120975cb4`, 2026-12-24 21:46 ve 21:49 — sorular ve seçenekler
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-25 20:34 — kararların ve eksik yazının listelenmesi
- Aynı oturum, 2026-12-25 20:37 — "o kararları ben verdim, ekran 14 için … önerini de kabul ediyorum"

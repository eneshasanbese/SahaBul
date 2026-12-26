---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [arayuz, mobil]
kaynak:
  - wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Bağlantı koparsa şerit çıkar; il, ilçe, tarih ve saat pencereden seçilir

> Sayfa açıldıktan sonra bağlantı koparsa altta şerit çıkar, pencere açıksa hata pencerede yazar. Uzun listeler 20'şer gelir. Seçim alanları ortak bir seçim penceresi açar.

## Karar
Ayrıntı [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 3. ve 4. bölümünde (Şerit, Seçim penceresi, Küçük yükleniyor işareti, Liste devamı, İşlem hatası) ve Ekran 7'nin Filtrele penceresinde.

- **Şerit:** "Bağlantı kurulamadı." ve "Yeniden dene"; 4 saniye durur. Açık temada koyu, karanlık temada açık; temalara üç renk eklendi.
- **Pencere açıkken** şerit çıkmaz: hata ana düğmenin üstünde yazar, yazılanlar silinmez.
- **Kalp ve favoriden çıkarma** ekrana hemen yansır; işlem yapılamazsa eski hâline döner.
- **Ana düğme** yanıt beklerken içinde küçük yükleniyor işareti döner.
- **Liste devamı:** Son kart görününce sonraki 20 kayıt gelir; gelmezse "Devamı yüklenemedi. Yeniden dene" yazar. Saha arama'da kartların üstündeki parçalar yerinde kalır.
- **Seçim penceresi:** Satıra dokununca seçer ve kapanır. İl ve ilçede arama alanı var, sıra Türk alfabesidir; ilçede ilk satır "Bütün ilçeler". Tarih "Cmt 26 Aralık" biçiminde; tarih bugünse başlamış saatler listede yok.

## Bağlam
Agent'ın "her bilgisayarda aynı" kontrolünde bulduğu altı konudan ikisi yeni görünüm gerektiriyordu. Kullanıcı "şerit ve il seçimini önce çiz" dedi. Agent 13 telefon çizdi ve çizerken çıkan beş konuyu öneri olarak işaretledi. Kullanıcı "önerileri onaylıyorum" dedi.

## Gerekçe
- Bu durumlar yazılmazsa iki bilgisayardaki yapay zekâ bunları farklı yapabilir.
- Pencere açıkken şerit pencerenin arkasında kalır; hata bu yüzden pencerenin içinde yazar.

## Vazgeçilen seçenekler
- **Her işlem hatasında şerit:** Agent'ın ilk önerisiydi ("Gönder" örneğiyle). Çizerken şeridin pencerenin arkasında kalacağı görülünce pencerede hata yazısına döndü.

## Sonuçlar
- Agent çizimde olmayan iki ayrıntı ekledi ve bildirdi: ilçe aramasına yazı yazılınca "Bütün ilçeler" satırı gizlenir; il listesi yüklenirken pencerede küçük yükleniyor işareti döner, yüklenemezse "Bağlantı kurulamadı." ve "Yeniden dene" yazar.
- Sunucu hatası ve oturum düşmesinin yazıları sonradan kararlaştı: [[2026-12-26-sunucu-hatasi-ve-oturum-dusmesi]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — sunucu hatası yazılarının durduğu, sonra kapanan soru
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]] — pencere aramasında da geçen harf kuralı
- [[2026-12-18-il-ilce-aramasi]] — il ve ilçe seçiminin önceki kararı
- [[2026-12-26-sunucu-hatasi-ve-oturum-dusmesi]] — sunucu hatası ve oturum düşmesinde ne yazdığı
- [[2026-12-26-ikinci-parca-olcu-ayrintilari]] — seçim penceresinin Filtrele'nin üstünde açılması

## Kaynaklar
- Oturum `1fe9ef95-7618-4b21-bf71-33dcb2a0e007`, 2026-12-24 19:19 — şerit ve il seçimi önerisi
- Aynı oturum, 2026-12-24 19:27 — "şerit ve il seçimini önce çiz"
- Aynı oturum, 2026-12-24 19:49 — 13 telefonluk çizim ve beş öneri
- Aynı oturum, 2026-12-24 19:53 — "önerileri onaylıyorum, docs'a yaz"
- Aynı oturum, 2026-12-24 19:57 — çizimsiz eklenen iki ayrıntının bildirilmesi

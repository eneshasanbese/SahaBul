---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [isletme, takvim, arayuz]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Saha saatleri, fiyatlar ve takvim ekranı ayrıntıları

> Her ileri tarihli değişikliğin ayrı kutusu olur; takvimde işlemden sonra yenilenemeyen saatlerin yerine hata görünür.

## Karar
Ayrıntı [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 17 ve 19'da ve 15, 16 numaralı prompt'lardadır.

- **İleri tarihli değişiklikler:** Her birinin ayrı kutusu vardır, yalnız farklı olan günler yazılır.
- **Fiyat alanı** "1500" ile "1.500"ü aynı sayar; kuruş virgülle de noktayla da yazılır.
- **Kaydetme sürerken** günlere ve tarihe dokunulmaz.
- **Takvimde saha değişince** seçili gün korunur.
- **İşlemden sonra saatler yenilenemezse** eski saatler yerine hata görünümü çıkar.
- **Telefon rezervasyonunda bağlantı koparsa** ve yeniden denemede o saatte aynı müşterinin kaydı varsa işlem başarılı sayılır.
- **Pencere açıkken sahip askıya alınırsa** çalışanın penceresi kapanır, askı kutusu görünür.
- **Büyük yazıda** saatler bölünmez, saat sütunu genişler.

## Bağlam
Agent 15 ve 16'yı yazarken verdi ve bildirdi. Kullanıcı 15'inkileri 16'ya geçerken, 16'nınkileri 17'ye geçerken onayladı; takvimin kendiliğinden yenilenmesini açık bıraktı, 2026-12-28'de karar verdi: [[2026-12-28-saatler-uygulama-one-gelince-yenilenir]].

## Gerekçe
- Eski saatler ekranda kalsaydı sahip aynı işlemi yeniden yapabilirdi.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- 04'te, arkada yenileme sürerken istenen ikinci yenileme artık hemen gönderilir; yoksa yeni açılan saat kapalı görünebiliyordu.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-28-saatler-uygulama-one-gelince-yenilenir]] — o gün açık bırakılan yenilenme sorusunun cevabı
- [[2026-12-25-isletme-ekranlari-kurallari]] — ekranların önceki kuralları
- [[2026-12-26-isletme-saha-ve-takvim-ayrintilari]] — backend tarafındaki ayrıntılar
- [[2026-12-26-calisma-saatleri-secilen-tarihe-gore]] — listenin gösterdiği tarih
- [[2026-12-30-isletme-ekranlari-kod-ayrintilari]] — kod yazılırken netleşen ayrıntılar

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 20:23 — 15'in kararları
- Aynı oturum, 2026-12-26 20:48 — "burada verdiğin kararları da onaylıyorum"
- Aynı oturum, 2026-12-26 20:59 — 16'nın kararları
- Aynı oturum, 2026-12-26 21:08 — "geri kalan kararları onaylıyorum"
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-28 21:30 — yenilenme sorusunun kapanması

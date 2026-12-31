---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [rapor, arayuz]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Rapor ayrıntıları

> Rezervasyonu olan saat hep açık sayılır, yayında olmayan sahanın saatleri de rapora girer.

## Karar
Hesap kuralları [FR-59 ve FR-60](../../docs/02-functional-requirements.md)'ta; ekran ve yazım biçimleri [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 21 ve "Yazım biçimleri"nde, kalanı [36](../../docs/prompts/36-report-api.md) ve [37](../../docs/prompts/37-report-screen.md) numaralı prompt'lardadır.

- **Rezervasyonu olan saat,** çalışma saatleri sonradan değişse de açık sayılır; yoksa doluluk %100'ü geçebilirdi.
- **Yayında olmayan sahanın saatleri** de sayılır, çünkü sahanın hangi günlerde yayında olduğu saklanmıyor. Sahip, doluluğun düşmemesi için bu saatleri kapatabilir.
- **Tarih aralığının** uzunluk sınırı yoktur. Seçerken başlangıçtan önceki güne dokunulursa o gün yeni başlangıç olur; yalnız başlangıç seçiliyse tek gün uygulanır.
- **Başka yılın tarihi** yılıyla yazar: "28 Ara 2025 – 5 Oca 2026".
- **Sayının eki** okunuşa uyar: "184'ü", "1.000'i". Dolu saat yoksa "339 açık saatin hiçbiri dolmadı." yazar.
- **Seçimler saklanmaz:** Uygulama yeniden açılınca "Bütün sahalar" ve "Bu ay" gelir. Sahalar ilk kez yüklenirken alan "Bütün sahalar" yazar ve dokunulmaz.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde bunların onaylanmış sayılacağı söylenince "Onaylıyorum" dedi. Özette, yayında olmayan sahanın yüzdeyi düşürmesi ayrıca gösterildi.

## Gerekçe
Agent'ın yazdığı gerekçeler maddelerin içindedir; diğerleri için gerekçe yazılmadı.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Beş sahanın bir yıllık raporu geliştirme bilgisayarında yaklaşık 1 saniye sürdü; Render'ın ücretsiz planında daha yavaş olabilir.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-20-calisma-saati-gecmisi]] — geçmiş günlerin o günkü saatlerle hesaplanması
- [[2026-12-25-isletme-ekranlari-kurallari]] — raporun önceki kuralları
- [[2026-12-24-simge-tablosu-ve-yazim-bicimleri]] — tarih ve sayının yazılışı
- [[2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari]] — rapor ekranının kod yazılırken netleşen ayrıntıları

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 19:27 — 36'nın kararları
- Aynı oturum, 2026-12-27 21:40 — 37'nin kararları
- Aynı oturum, 2026-12-28 21:47 — toplu onay

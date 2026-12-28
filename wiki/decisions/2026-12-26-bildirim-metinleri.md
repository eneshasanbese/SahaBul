---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [arayuz, bildirim]
kaynak:
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-2.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Bildirim metinleri

> Başlık olayı, açıklama hangi maç olduğunu söyler; kişi adı ve ilanın kapanma nedeni yazmaz.

## Karar
Bütün türlerin metni [arayüz dokümanındaki](../../docs/05-ui-ux-guidelines.md) Ekran 6'dadır.

- **Açıklama:** Rezervasyon, ilan ve istek bildirimlerinde maçın sahası, tarihi ve saati yazar. İadede tutar yazar.
- **Kişi adı** bildirimde yazmaz; uygulamanın içinde görünür.
- **İlan kapanınca** istek gönderene "İlan kapandı" gider, nedeni yazmaz. Rezervasyon iptal edildiyse "Maç iptal edildi" yazar.
- **Telefon bildirimi** ile Bildirimler ekranındaki kayıt aynı metni taşır.

## Bağlam
Ekran 6'da yalnız simgeler yazılıydı, metinler açık soruydu. Agent her tür için başlık ve açıklama önerdi. Kullanıcı tabloyu, ilan sahibi, istek gönderen, sahip ve çalışan bildirimlerinde hangi maç olduğunun yazması şartıyla onayladı; öneri zaten böyleydi.

## Gerekçe
- Bildirim telefonun kilit ekranında da görünür; kişi adı bu yüzden yazmaz.
- Neden yazılsaydı ilan sahibinin askıya alındığı başkalarına duyurulmuş olurdu.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
Metinleri backend olay anında oluşturur; [veri modelindeki](../../docs/04-database-design.md) `title` ve `body` alanlarına yazılır.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan bildirim metinleri sorusu
- [[2026-12-23-ilan-kapaninca-bildirim]] — ilan kapanınca bildirimi kimin aldığı
- [[2026-12-18-firebase-yalniz-bildirim]] — telefon bildiriminin gönderilme yolu
- [[2026-12-19-askiya-almanin-etkileri]] — bildirimde belli edilmeyen askı
- [[2026-12-26-ekranlar-arasi-gecisler]] — bildirime dokununca açılan ekran
- [[2026-12-26-bildirim-okundu-kurali]] — bildirimin ne zaman okunmuş sayıldığı
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — iade bildirimini kimin aldığı

## Kaynaklar
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-26 00:15 — bildirim tablosu önerisi
- Aynı oturum, 2026-12-26 11:12 — "tabloyu da onaylıyorum"

---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [calisan, e-posta, veritabani]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27-2.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Kodu gitmeyen davetli ayrı işaretlenir

> Bir kişinin e-postası gönderilemezse yalnız o kişi "Kod gitmedi" olur; diğerlerinin daveti geçerli kalır.

## Karar
Kural [FR-13](../../docs/02-functional-requirements.md)'te, etiket ve yazılar [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 20'dedir. Sahip, işaretli kişiye yeni kod gönderebilir veya davetini iptal edebilir.

## Bağlam
Agent 30'da, tek kişiye bile e-posta gitmezse davetin hiç kaydedilmemesine karar verip bildirmişti. Kullanıcı 31 bitince bunu değiştirdi.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **Bir e-posta gitmezse daveti kaydetmemek:** Agent'ın ilk kuralıydı.

## Sonuçlar
- [Veritabanı tasarımında](../../docs/04-database-design.md) davet edilen kişi tablosuna `code_sent_at` eklendi; boşsa kod gitmemiş sayılır.
- Bu kural yüzünden agent dört ayrıntı ekledi, kullanıcı onayladı:
  - Kod hiç kimseye gitmezse davet kaydedilmez, form açık kalır.
  - Bazılarına gitmezse form kapanır ve kaç kişiye gitmediği şeritte yazar.
  - Yeni kod da gitmezse kişi "Kod gitmedi" kalır, eski kodu çalışmaz.
  - Gitmedi sayılan e-posta sonradan ulaşırsa kod yine kabul edilir.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — davetin kuralları
- [[2026-12-19-e-posta-brevo]] — kodları gönderen servis
- [[2026-12-27-davet-ve-calisan-ayrintilari]] — davetin diğer ayrıntıları

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-27 14:56 — agent'ın ilk kuralı
- Aynı oturum, 2026-12-27 16:03 — kullanıcının değişikliği
- Aynı oturum, 2026-12-27 16:11 ve 16:25 — dört ayrıntı ve onayı

---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [arayuz, bildirim]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Bildirim dokununca okunmuş sayılır

> Dokunulan bildirim okunur; "Tümünü okundu say" hepsini okunmuş yapar, ekranı açmak tek başına yapmaz.

## Karar
Kural [FR-57](../../docs/02-functional-requirements.md)'de, bağlantının yeri [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 6'dadır.

## Bağlam
Okunmamış bildirimin rengi ve sayısı yazılıydı, ne zaman okunmuş olacağı yazmıyordu. Agent üç seçenek sundu; kullanıcı üçüncüsünü seçti.

## Gerekçe
Kullanıcı gerekçe belirtmedi. Seçenekte yazan yararı: bakılmayan bildirim belli olur, hepsine tek tek dokunmak gerekmez.

## Vazgeçilen seçenekler
- **Ekran açılınca hepsinin okunması:** Agent'ın önerisiydi.
- **Yalnız dokunulanın okunması:** Sayıyı sıfırlamak için her bildirime tek tek dokunmak gerekirdi.

## Sonuçlar
Ekranın başlığına bir bağlantı eklendi. Agent, bağlantının yalnız okunmamış bildirim varken görünmesini ekledi ve bildirdi.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-26-bildirim-metinleri]] — aynı ekrandaki metinler
- [[2026-12-27-davet-ve-calisan-ayrintilari]] — rolü değişen kişinin bildirimleri
- [[2026-12-27-bildirim-izni-ilk-giristen-sonra]] — uygulama açıkken gelen bildirim

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 14:21 ve 14:22 — soru ve "Dokununca + Tümünü okundu say" cevabı
- Aynı oturum, 2026-12-26 14:34 — bağlantının ne zaman görüneceği

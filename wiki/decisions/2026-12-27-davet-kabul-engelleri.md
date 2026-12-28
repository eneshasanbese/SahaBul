---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [calisan, arayuz]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Daveti kabul edemeyen kişi nedenini görür

> Oyuncu girişe yönlendirilir ve kodu yeniden yazmaz; kabul edemeyen hesap nedenini, davet eden işletme askıdaysa yalnız işletmeyle görüşmesi gerektiğini okur.

## Karar
Kural [FR-67](../../docs/02-functional-requirements.md)'de, yazılar [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 4'tedir.

- **Oyuncu hesabı olan kişi** giriş yapmadan e-postasını ve doğru kodu girerse "Önce giriş yap" görür. Girişten sonra davet ekranı kod dolu olarak açılır.
- **Sahip, yönetici, başka işletmenin çalışanı ve askıdaki hesap** kendi nedenini görür.
- **Davet eden işletmenin sahibi askıdaysa** neden yazılmaz, işletmeyle görüşmesi istenir.

## Bağlam
Davet ekranı iki adımlı olunca bu hesapların 1. adımda ne göreceği açık kalmıştı. Agent 30'dan önce iki soruyu üçer seçenekle sordu; kullanıcı ikisinde de önerileni seçti.

## Gerekçe
Agent'ın önerirken yazdıkları:
- Kodu bilen kişi e-postanın sahibidir; kendi hesabının nedenini görmesi başkasının bilgisini açığa çıkarmaz.
- İşletmenin askıda olduğu, henüz çalışanı olmayan birine söylenmez.

## Vazgeçilen seçenekler
- **Girişten sonra kodu yeniden yazdırmak:** Yapması daha kolay, kişi için daha uzundu.
- **Oyuncunun parolasını davet ekranında sormak:** FR-67 değişir, yanlış parola kilidi bu ekranda da gerekirdi.
- **İşletmenin askısını açıkça yazmak.**
- **Bütün durumlarda tek ortak yazı:** Kişi sorunun kendi hesabında mı işletmede mi olduğunu anlamazdı.

## Sonuçlar
- Kod yalnız uygulama açıkken saklanır: [[2026-12-27-davet-ve-calisan-ayrintilari]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan soru
- [[2026-12-26-davet-ekrani-iki-adim]] — sorunun çıktığı karar
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — davetin kabul kuralları
- [[2026-12-26-ekranlar-arasi-gecisler]] — girişten sonra açılan ekran
- [[2026-12-27-davet-ve-calisan-ayrintilari]] — aynı prompt'larda çıkan ayrıntılar

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-27 14:18 — iki soru ve seçenekleri
- Aynı oturum, 2026-12-27 14:22 — kullanıcının seçimi

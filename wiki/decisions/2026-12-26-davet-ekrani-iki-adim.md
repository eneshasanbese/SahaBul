---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [arayuz, hesap]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Davet ekranı iki adımlıdır

> Giriş yapmamış kişi önce e-postasını ve kodu girer; telefon ve parola ancak kod doğrulanınca sorulur.

## Karar
Ayrıntı [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 4'te, kural [FR-67](../../docs/02-functional-requirements.md)'dedir.

- **1. adım:** e-posta ve davet kodu.
- **2. adım:** hesabı olmayan veya kaydını tamamlamamış kişiye telefon ve parola, pasif hesabın sahibine yalnız yeni parola.

## Bağlam
Dokümanda girişsiz kişi için iki ayrı form vardı. Agent, uygulamanın e-postayı ve kodu görmeden hangi formu göstereceğini bilemeyeceğini fark edip sordu; iki adımı kullanıcı seçti.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi. Hesabın durumu, kod doğrulanınca backend'den öğrenilir.

## Vazgeçilen seçenekler
- **Tek ekranda kişiye göre iki form:** Hangisinin açılacağı baştan bilinemiyordu.

## Sonuçlar
- Agent yazarken şunları ekledi ve bildirdi: giriş yapmış oyuncuda tek adım kalması; adım yazıları ve "Devam et" düğmesi; hata yazısının diğer kod ekranlarıyla aynı olması; kod 2. adımda geçersizleşirse 1. adıma dönülmesi; kodun doğrulanmasının kontenjandan yer ayırmaması.
- Daveti kabul edemeyecek veya önce giriş yapması gereken hesabın 1. adımda ne göreceği o gün açık kaldı, 2026-12-27'de kararlaştırıldı: [[2026-12-27-davet-kabul-engelleri]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu ekranda açık kalmış sorunun listesi
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — davetin kabul kuralları
- [[2026-12-24-hesap-ekranlari-kurallari]] — aynı düzeni kullanan parola sıfırlama
- [[2026-12-26-ekranlar-arasi-gecisler]] — davetten sonra açılan ekran
- [[2026-12-27-davet-kabul-engelleri]] — burada açık kalan sorunun cevabı
- [[2026-12-27-davet-ve-calisan-ayrintilari]] — ekranın sonradan eklenen ayrıntıları

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 12:10 — sorunun bildirilmesi
- Aynı oturum, 2026-12-26 12:24 — "davet ekranı iki adımlı olsun"

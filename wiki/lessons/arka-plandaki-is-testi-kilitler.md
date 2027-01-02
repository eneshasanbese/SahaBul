---
tur: ders
durum: tamamlandi
guncelleme: 2027-01-01
tags: [test, backend]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-3.jsonl
---

# Arka planda süren iş sıradaki testi kilitleyebilir

> Her testten önce, önceki testin arka planda süren işleri beklenir; yoksa tablo temizliğiyle kilitlenir.

## Belirti
- GitHub'daki 25 numaralı pipeline integration aşamasında düştü: `CancellationTest` tabloları boşaltırken "deadlock detected" hatası aldı.
- Aynı testler bilgisayarda geçiyordu; hata her koşuda çıkmıyordu.

## Kök neden
- Rezervasyon iptal edilince uygulama telefon bildirimini arka planda hazırlar. Test bittiğinde bu iş bazen sürer.
- Sıradaki test başlarken `TRUNCATE` ile tabloları boşaltır. İkisi aynı ana denk gelince birbirini bekler.
- Uygulamada hata yoktu; sorun testlerin hazırlığındaydı.

## Çözüm
- `support/BackgroundWorkListener` her testten önce arka plandaki işlerin bitmesini bekler. Bütün testlerde, ajanın yazdıklarında da kendiliğinden çalışır.
- Hata geçici kopyada bilerek oluşturuldu: 150 zorlama testinden düzeltmeden önce 5'i düştü, sonra hiçbiri düşmedi.

## Önlem
- Ara sıra düşen aşamada "Re-run failed jobs" ile geçilmez; önce neden bulunur.
- GitHub, test kayıtlarını giriş yapmadan göstermez. Kullanıcının `[ERROR]` satırlarını yapıştırması en kısa yoldur.

## Bağlantılar
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — düşen aşamanın bulunduğu pipeline
- [[test-sonucu-saate-ve-internete-bagli-kalmaz]] — ara sıra düşen testlerin diğer nedenleri
- [[sahabul-web]] — SahaBul-Web'in konusu

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2027-01-01 10:41 ve 10:42 — düşen aşama ve kullanıcının yapıştırdığı hata
- Aynı oturum, 2027-01-01 10:55 — neden, düzeltme ve deneme

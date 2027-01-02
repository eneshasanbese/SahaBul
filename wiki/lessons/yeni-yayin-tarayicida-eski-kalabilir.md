---
tur: ders
durum: tamamlandi
guncelleme: 2027-01-02
tags: [web, backend, yayinlama]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-02.jsonl
---

# Yeni yayın, siteyi daha önce açmış tarayıcıda görünmeyebilir

> Sayfanın değiştiği dosya tarihinden değil içeriğinden anlaşılır; tarih her yayında aynıysa tarayıcı eski sayfada kalır.

## Belirti
- 36 numaralı pipeline'ın altı aşaması da geçti ve sunucu yeni dosyaları veriyordu. Siteyi daha önce açmış tarayıcı ise eski sayfayı göstermeye devam etti.
- Ctrl + F5 ile yeni sürüm geliyordu. Siteyi ilk kez açan sorunu görmüyordu.

## Kök neden
- Sayfa her açılışta sunucuya "değişti mi?" diye sorulur. Sunucu bunu dosyanın tarihine bakarak cevaplıyordu.
- Yayınlanan imajdaki dosyaların tarihi her yayında aynıdır: 1 Şubat 1980. Cevap bu yüzden hep "değişmedi" (304) oldu.
- Eski sayfa eski JavaScript ve CSS dosyalarını gösterdiği için değişikliklerin hiçbiri görünmedi.

## Çözüm
- Sunucu, sayfanın içeriğinden üretilen bir ETag gönderir. Dosya tarihini (`Last-Modified`) göndermez, tarayıcıdan gelen tarihi de dikkate almaz. Kullanıcı bunu 2027-01-02'de böyle istedi.
- `assets/` içindeki dosyalara dokunulmadı; içerikleri değişince adları da değişir.
- Dört test yazıldı; üçü düzeltmeden önce düştü. Dördüncüsünün boşuna geçmediği ETag sabitlenerek görüldü.
- Gerçek imajın iki sürümüyle yeni yayın taklit edildi. 37 numaralı pipeline yayına çıkınca canlıda da doğrulandı: yalnız eski tarihi bilen tarayıcı yeni sayfayı alıyor.

## Önlem
- Yayından sonra siteye, onu daha önce açmış bir tarayıcıyla da bakılır. Sunucuya doğrudan sorulan istek bu hatayı göstermez.
- Dosya tarihine dayanan kontrol, imajla yayınlanan uygulamada kullanılmaz.

## Bağlantılar
- [[2026-12-30-web-arayuzu-react-ile]] — sayfaları backend'in sunması kararı
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — yeşil pipeline'ın göstermediği hata
- [[sonuc-kontrol-edilmeden-dogru-sayilmaz]] — aynı yaklaşım: sonuç yerinde kontrol edilir
- [[2027-01-01-ai-agent-eksik-testleri-yazar]] — düzeltmenin yayınını bir kez durduran ajan aşaması
- [[sahabul-web]] — SahaBul-Web'in konusu

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2027-01-02 12:24 — hatanın canlıda bulunması
- Aynı oturum, 2027-01-02 12:47 — kullanıcının düzeltmeyi tarif etmesi
- Aynı oturum, 2027-01-02 12:49 – 13:08 — testler, düzeltme ve iki imajla deneme
- Aynı oturum, 2027-01-02 14:17 — canlıda doğrulama

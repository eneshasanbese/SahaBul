---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [backend, yayinlama]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# Supabase'e geçişe giriş modülü yayına alınınca bir kez bakılır

> Giriş modülü Render'da çalışıyorsa Spring Boot kesinleşir ve Supabase seçeneği kapanır.

## Karar
Giriş modülü yayına alınınca bir kez kontrol edilir. Üç ölçüt de sağlanırsa Supabase seçeneği kapanır:
1. Telefondaki uygulama, Render'daki backend üzerinden kayıt olup giriş yapabiliyor.
2. Doğrulama kodu e-postaya geliyor.
3. Yetkisiz rolle yapılan istek backend'de reddediliyor.

## Bağlam
Supabase yedek seçenekti, ama ne zaman ve neye göre geçileceği yazılı değildi. Agent'ın önceki oturumdaki önerisi cevapsız kalmıştı.

## Gerekçe
- Geçiş geciktikçe giriş sistemi, roller ve iş kuralları yeniden yazılacağı için pahalılaşır.
- Giriş modülü Docker, Render, Neon, e-posta ve yetki kontrolünü erkenden birlikte dener.

## Vazgeçilen seçenekler
- **Tarih belirlememek:** Rezervasyon ve ödemeden sonra geçmek neredeyse baştan başlamak olurdu.
- **Yedekten şimdi vazgeçmek:** Yayınlama tıkanırsa çıkış yolu kalmazdı.

## Sonuçlar
- **Kontrol 2027-01-02'de tamamlandı, üç ölçüt de sağlandı; Supabase seçeneği kapandı.** Kayıt, giriş ve e-posta kodu telefonda çalıştı. Oyuncu hesabı canlıda yönetici, sahip ve çalışan adreslerinden altısını istedi, hepsi 403 aldı.
- Bir ölçüt takılırsa önce nedenine bakılır. E-posta gibi Supabase'in de kendiliğinden çözmeyeceği sorun geçiş nedeni sayılmaz.
- Karar çalışma düzenine aittir; mimari dokümanına yazılmadı.

## Bağlantılar
- [[2026-12-18-backend-spring-boot]] — Supabase'i yedek yapan karar
- [[acik-kararlar]] — bu kontrolün kapandığı liste

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-19 10:35 — seçenekler ve ölçütler
- Aynı oturum, 10:38 — kullanıcının seçimi
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2027-01-02 11:11 — yetkisiz rolün canlıda reddedilmesi

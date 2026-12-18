---
tur: konu
durum: aktif
guncelleme: 2026-12-18
tags: [acik-kararlar, odeme, backend, mobil, oturum]
kaynak:
  - wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.2026-12-18.jsonl
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
  - wiki/raw/sessions/82dd18bb-fd17-41d9-86d4-6a47d1dc719f.jsonl
  - wiki/raw/sessions/634e184b-973e-4792-ab53-1b578a13c7fb.jsonl
---

# Açık kararlar

> Henüz verilmemiş kararlar ve doğrulanmamış bilgiler.

## iyzico anahtarları
Kullanıcı test hesabını açtı ve panele girebiliyor, ama anahtarlar henüz denenmedi. Agent, mimariye geçmeden küçük bir test ödemesi ve iadesi yapılmasını önerdi. Engel çıkarsa ödeme kararı yeniden ele alınır.

## E-posta servisi
Doğrulama, parola sıfırlama ve çalışan daveti kodlarını gönderecek servis seçilmedi. `docs/03-technical-architecture.md` yazılırken sorulmalı.

## Yayınlama yeri
Backend'in ve veritabanının nerede yayınlanacağı kesin değil. Agent backend için Render'ı, veritabanı için Neon'u önerdi. `docs/03-technical-architecture.md` yazılırken yeniden sorulmalı.

## Flutter'da backend çağrıları
Çağrıların kodda nasıl düzenleneceğine sonra karar verilecek. Agent, Supabase'e geçişte ekranlar değişmesin diye yalnız `repositories/` katmanında durmalarını önerdi.

## Supabase'e geçiş kontrol noktası
Agent; kayıt, giriş ve bir rol kontrolü yayına alınınca Spring Boot ile devam edilip edilmeyeceğine bakılmasını önerdi. Kullanıcı bu öneriye cevap vermedi.

## Bağlantılar
- [[2026-12-18-backend-spring-boot]] — yayınlama, çağrı düzeni ve kontrol noktasının bağlı olduğu karar
- [[2026-12-18-postgresql-ve-flyway]] — barındırma yeri belli olmayan veritabanı
- [[2026-12-18-uygulamadan-odeme-iyzico-sandbox]] — anahtarların bağlı olduğu karar
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]] — e-posta servisini gerektiren karar

## Kaynaklar
- Oturum `aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de`, 2026-12-18 14:30 — iyzico araştırması
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:08 — iyzico hesabının açılması
- Aynı oturum, 15:33 — e-posta servisi seçiminin mimariye bırakılması
- Aynı oturum, 22:53 — anahtar denemesi önerisi
- Oturum `82dd18bb-fd17-41d9-86d4-6a47d1dc719f`, 2026-12-18 13:48 ve 13:53 — Render, Neon, `repositories/` ve kontrol noktası önerileri
- Oturum `634e184b-973e-4792-ab53-1b578a13c7fb`, 2026-12-18 15:10 — yayınlama ve çağrı düzeninin açık bırakılması

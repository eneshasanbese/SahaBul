---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [veritabani, backend]
kaynak:
  - wiki/raw/sessions/634e184b-973e-4792-ab53-1b578a13c7fb.jsonl
  - wiki/raw/sessions/82dd18bb-fd17-41d9-86d4-6a47d1dc719f.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Veritabanı PostgreSQL, tablolar Flyway ile

> Veritabanı PostgreSQL'dir; tablolar Flyway'in SQL migration dosyalarıyla oluşturulur.

## Karar
- Veritabanı PostgreSQL'dir.
- Tablolar Flyway ile oluşturulur.

## Bağlam
Agent bu ikisini, Spring Boot'tan Supabase'e geçişi ucuz tutmak için önerdi. Kullanıcı öneriyi wiki'ye işleme sırasında kabul etti.

## Gerekçe
Agent'ın önerisindeki nedenler:
- Supabase de PostgreSQL kullandığı için tabloların çoğu aynen taşınabilir.
- Şema SQL dosyalarında durursa taşınabilir kalır.

## Vazgeçilen seçenekler
- **Şemayı Hibernate'e otomatik ürettirmek:** Elde taşınabilir SQL kalmaz.

## Sonuçlar
- Her şema değişikliği bir migration dosyası olarak yazılır.
- Veritabanı Neon'da barındırılır: [[2026-12-19-render-ve-neon-ucretsiz-plan]].

## Bağlantılar
- [[2026-12-18-backend-spring-boot]] — veritabanını kullanan backend ve Supabase yedeği
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — veritabanının barındırıldığı yer
- [[2026-12-20-veri-modeli-24-tablo]] — oluşturulacak tablolar

## Kaynaklar
- Oturum `634e184b-973e-4792-ab53-1b578a13c7fb`, 2026-12-18 15:10 — kullanıcının kararı
- Oturum `82dd18bb-fd17-41d9-86d4-6a47d1dc719f`, 2026-12-18 13:53 — öneri ve nedenleri

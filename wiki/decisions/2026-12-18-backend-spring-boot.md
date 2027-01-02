---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [backend, mobil]
kaynak:
  - wiki/raw/sessions/82dd18bb-fd17-41d9-86d4-6a47d1dc719f.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Backend Spring Boot ile yazıldı, yedek seçenek Supabase'di

> Backend'i Spring Boot ile kendimiz yazıyoruz; Supabase yedeği 2027-01-02'de kapandı.

## Karar
- Backend Spring Boot ile yazılır.
- Spring Boot yürümezse Supabase'e geçilir.
- Mobil uygulama `mobile/`, backend `backend/` klasöründe durur.

## Bağlam
Kullanıcı önce Spring Boot ile Firebase arasında kaldı: Firebase'i pek bilmiyordu, Spring Boot'ta ise Docker ve ücretsiz sunucu bulma konusunda çekincesi vardı. Supabase'i sonradan kendisi sordu.

## Gerekçe
Kullanıcı Spring Boot'u neden seçtiğini söylemedi. Agent'ın karşılaştırmasında Spring Boot lehine şunlar vardı:
- 15'ten fazla ilişkili tablo, ilişkisel veritabanına doğal olarak uyar.
- Rol ve yetki kontrolü backend'de Spring Security ile yapılabilir.

## Vazgeçilen seçenekler
- **Firebase:** Başlangıcı daha hızlıdır. Join olmadığı için veri tekrarı gerekir, yetki için Security Rules öğrenilmelidir ve Cloud Functions faturalandırma hesabı ister.
- **Supabase (yedek):** Agent'ın son önerisiydi; hazır giriş sistemi ve PostgreSQL verir, ayrı sunucu istemez. Yetki için Row Level Security öğrenilmelidir.

## Sonuçlar
- Spring Boot canlıda çalıştığı için Supabase'e geçiş seçeneği 2027-01-02'de kapandı: [[2026-12-19-supabase-kontrol-noktasi]].
- Giriş sistemi, rol kontrolü ve iş kuralları elle yazılır. Supabase'e geçilirse bunlar yeniden yazılır; geçiş geciktikçe pahalılaşır.
- Backend'in ayrıca yayınlanması gerekir: [[2026-12-19-render-ve-neon-ucretsiz-plan]].

## Bağlantılar
- [[2026-12-18-postgresql-ve-flyway]] — bu backend'in veritabanı; Supabase'e geçişi de kolaylaştırır
- [[2026-12-18-firebase-yalniz-bildirim]] — Firebase'in yalnız telefon bildirimi için kullanılması
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — yayınlama yeri
- [[2026-12-19-supabase-kontrol-noktasi]] — yedeğe geçişe ne zaman bakılacağı
- [[2026-12-19-flutter-provider-ve-katmanlar]] — Flutter'daki backend çağrıları
- [[2026-12-19-backend-mvc-klasor-yapisi]] — backend'in klasör ve katman yapısı
- [[2026-12-28-tek-backend-sahabul-web-deposunda]] — backend kodunun durduğu depo

## Kaynaklar
- Oturum `82dd18bb-fd17-41d9-86d4-6a47d1dc719f`, 2026-12-18 13:46 — ayrı klasör isteği
- Aynı oturum, 13:48 — Firebase karşılaştırması
- Aynı oturum, 13:51 — Supabase karşılaştırması
- Aynı oturum, 13:52 — kullanıcının kararı
- Aynı oturum, 13:53 — geçişte yeniden yazılacak kısımlar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2027-01-02 11:11 — Supabase seçeneğinin kapanması

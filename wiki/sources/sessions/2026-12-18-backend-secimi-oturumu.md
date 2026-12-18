---
tur: kaynak
durum: tamamlandi
guncelleme: 2026-12-18
tags: [backend, veritabani, pdd]
kaynak:
  - wiki/raw/sessions/82dd18bb-fd17-41d9-86d4-6a47d1dc719f.jsonl
oturum: 82dd18bb-fd17-41d9-86d4-6a47d1dc719f
ajan: claude-code
---

# Backend seçimi oturumu

> Firebase, Supabase ve Spring Boot karşılaştırıldı; Spring Boot seçildi ve çalışma sırası çıkarıldı.

## Amaç
Klasör yapısını ve backend teknolojisini belirlemek.

## Ne yapıldı
- Üç seçenek ve ücretsiz yayınlama yolları karşılaştırıldı.
- `mobile/` ve `backend/` klasörleri boş olarak açıldı.
- Bilgisayarda Java 21, Flutter ve Docker'ın kurulu olduğu görüldü; Maven ve `psql` yok.
- Agent beş aşamalı bir çalışma sırası yazdı: planlama, kurulum, giriş sistemi ve ilk yayın, modüller, bitirme.

## Önemli prompt'lar ve sonuçları
| İstenen | Çıkan | Yapılan düzeltme |
|---|---|---|
| Spring Boot mu, Firebase mi? | Java biliniyorsa Spring Boot + PostgreSQL önerisi | Yok |
| Önerinin `proje.md` gereksinimlerine uyup uymadığı | Gereksinim bazında uygunluk tablosu | Yok |
| Supabase yayınlamada işe yarar mı? | Önerinin Supabase'e dönmesi | Kullanıcı Spring Boot'u seçti, Supabase yedek kaldı |
| Yapılacakların sırayla yazılması | 18 adımlık liste | Yok |

## Kararlar
- [[2026-12-18-backend-spring-boot]]
- [[2026-12-18-postgresql-ve-flyway]] — öneri bu oturumda geldi, kullanıcı kararı sonraki oturumda verdi

## Sorunlar
Yok.

## Açık konular
- [[acik-kararlar]] — yayınlama yeri, geçiş kontrol noktası ve Flutter'daki backend çağrıları

## Bağlantılar
- [[acik-kararlar]] — bu oturumdan kalan konular

## Kaynaklar
- Oturum `82dd18bb-fd17-41d9-86d4-6a47d1dc719f`, 2026-12-18 13:46-14:04

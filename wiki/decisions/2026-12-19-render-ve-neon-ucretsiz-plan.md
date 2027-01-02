---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [yayinlama, backend, veritabani]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Backend Render'da, veritabanı Neon'da, ücretsiz planda

> Backend Render'da, PostgreSQL Neon'da yayınlanır; ikisi de ücretsiz plandadır.

## Karar
Render ve Neon'un ücretsiz planları kullanılır. Güncel hâli: [teknik mimari](../../docs/03-technical-architecture.md), 7. ve 12. bölüm.

## Bağlam
Yayınlama yeri, backend seçiminden beri açıktı. Agent ücretsiz planların sınırlarını web'den araştırıp üç seçenek sundu.

## Gerekçe
- Ücretsizdir ve Docker ile çalışır.
- Açılış yavaş gelirse teslim ayında Render'ın ücretli planına kod değişmeden geçilebilir.

## Vazgeçilen seçenekler
- **Render ücretli + Neon ücretsiz:** Backend uyumaz, ama ayda 7 dolardan başlayan ücreti vardır.
- **Google Cloud Run + Neon:** Faturalandırma hesabı ve kart ister, kurulumu daha karışıktır.

## Sonuçlar
- Backend 15 dakika istek almazsa uyur. Bu yüzden süreye bağlı kurallar zamanlanmış göreve değil, kayıttaki saate dayanır.
- Neon ayda 100 CU-saat verir. Agent'ın hesabına göre her dakika veritabanına giden bir görev bunu yaklaşık 17 günde bitirir; backend bu yüzden sürekli uyanık tutulmaz.
- Render'ın ücretsiz planı SMTP portlarını kapatır ve diski kalıcı değildir; e-posta ve fotoğraf kararlarını bu iki sınır belirledi.
- Frankfurt bölgesi 2026-12-26'da Render'ın ve Neon'un güncel listelerinde görüldü. Kart şartı doğrulanmadı: [[acik-kararlar]].

## Bağlantılar
- [[2026-12-18-backend-spring-boot]] — yayınlanan backend
- [[2026-12-18-postgresql-ve-flyway]] — Neon'da duran veritabanı
- [[2026-12-19-e-posta-brevo]] — SMTP engelinin etkilediği karar
- [[2026-12-19-fotograflar-veritabaninda]] — geçici diskin etkilediği karar
- [[acik-kararlar]] — hesap açarken doğrulanacaklar
- [[2026-12-26-sunucu-hatasi-ve-oturum-dusmesi]] — uyuyan backend için 3 dakikalık bekleme
- [[2026-12-26-teknik-altyapi-ayrintilari]] — 0,1 işlemciye göre kurulan Docker imajı
- [[2026-12-28-saatler-uygulama-one-gelince-yenilenir]] — saatlerin zamanlayıcıyla yenilenmemesinin nedeni
- [[2026-12-27-teslim-ve-uctan-uca-deneme]] — telefonda yayındaki backend'le deneme
- [[2026-12-28-tek-backend-sahabul-web-deposunda]] — yayınlanan backend'in deposu
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — yayını başlatan pipeline
- [[wifi-adres-sorgusu-baglantiyi-keser]] — backend'den değil ağdan gelen bağlantı hatası

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-18 23:06 — seçenekler ve araştırma
- Aynı oturum, 2026-12-19 10:19 — kullanıcının seçimi
- [Render ücretsiz plan](https://render.com/docs/free), [Render SMTP](https://render.com/articles/can-i-send-email-over-smtp-from-render), [Neon planları](https://neon.com/docs/introduction/plans)
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 13:23 — bölge listeleri

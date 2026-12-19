---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [backend, bildirim]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Backend MVC yapısında, arayüz ve impl ayrımıyla yazılır

> Klasörler katmana göre ayrılır; her controller ve service bir arayüzü uygular, hatalar tek yerde, bildirimler olaylarla işlenir.

## Karar
- `com/sahabul/` altında `entity`, `controller`, `service`, `repository`, `dto`, `exception`, `auth`, `config` ve `scheduler` bulunur.
- Controller ve service altında `interfaces/` ve `impl/` ayrılır; sınıf kendi arayüzünü uygular.
- Hata cevaplarını `GlobalExceptionHandler` üretir.
- Bildirimler observer kalıbıyla, Spring uygulama olaylarıyla yazılır. Service yalnız olay yayınlar; kayıt ve FCM gönderimi `service/listener/` altındadır.
- Ayarlar `application.properties` dosyasında, gizli değerler depoya girmeyen `backend/.env` dosyasında durur.

Güncel hâli: [teknik mimari](../../docs/03-technical-architecture.md), 3., 4., 5., 10. ve 11. bölüm.

## Bağlam
Agent'ın taslağında backend klasörleri modüle göre ayrılmıştı (`booking/`, `payment/` gibi). Kullanıcı yapıyı, bildirim yöntemini ve ayar dosyalarının içeriğini kendisi belirledi.

## Gerekçe
Kullanıcı nedenini söylemedi.

## Vazgeçilen seçenekler
- **Modüle göre klasörler:** Agent'ın taslağıydı.

## Sonuçlar
- Agent, yapıyı tamamlamak için şunları ekledi ve kullanıcıya listeledi: olaylar için `service/event/`, kayıt ve FCM için iki ayrı dinleyici, güvenlik hatalarının aynı handler'a yönlendirilmesi, 413 ve 500 hataları. Kullanıcı itiraz etmedi.
- `scheduler/` yalnız günlük temizlik yapar. Backend uyurken görev çalışmadığı için hiçbir kural ona bağlı değildir.

## Bağlantılar
- [[2026-12-18-backend-spring-boot]] — yapısı belirlenen backend
- [[2026-12-18-firebase-yalniz-bildirim]] — dinleyicinin kullandığı FCM
- [[2026-12-19-veritabaninda-oturum-kaydi]] — `auth/` klasöründeki oturum filtresi

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-19 10:47 — modüle göre ayrılmış taslak
- Aynı oturum, 11:35 — kullanıcının yapıyı belirlemesi
- Aynı oturum, 11:37 — agent'ın ekledikleri

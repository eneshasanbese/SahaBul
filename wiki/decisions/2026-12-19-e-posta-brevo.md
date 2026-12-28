---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [eposta, backend]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.2026-12-19.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# E-posta kodları Brevo ile gönderilir

> Doğrulama, parola sıfırlama ve çalışan daveti kodları Brevo'nun HTTPS API'siyle gider.

## Karar
E-posta servisi Brevo'dur. Güncel hâli: [teknik mimari](../../docs/03-technical-architecture.md), 10. bölüm.

## Bağlam
Render'ın ücretsiz planı SMTP'ye izin vermediği için HTTPS API'si olan bir servis gerekiyordu. Kullanıcının kendine ait alan adı yok.

## Gerekçe
- Belgelerinde alan adı şartı görünmüyor; Resend ise başkalarına göndermek için alan adı istiyor.
- Ücretsiz planı günde 300 e-posta verir.

## Vazgeçilen seçenekler
- **Resend:** Alan adı satın almak gerekirdi.
- **Gmail API'si:** Alan adı istemez, ama agent'a göre izin kurulumu en karışık seçenekti.

## Sonuçlar
- Gmail adresiyle gönderilirse Brevo gönderen adresini kendi adresiyle değiştirir; e-posta spam'e düşebilir. Kod ekranı bu yüzden spam klasörünü hatırlatır.
- Gönderim tek bir service'te durur. Alan adı alınırsa yalnız o service ve ayarları değişir.
- Kullanıcı Brevo'yu denedi ve çalıştığını bildirdi. E-postanın gelen kutusuna mı spam'e mi düştüğünü söylemedi.
- Brevo, 30 gün yeni bir IP adresi görmezse tanımadığı IP'lerden gelen API isteklerini engellemeye başlar. Yayına çıkınca bu ayar kontrol edilmelidir.

## Bağlantılar
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]] — kodla doğrulamayı getiren karar
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — SMTP engelinin kaynağı
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — toplu davet kodları
- [[2026-12-23-tamamlanmamis-kayit]] — parola sıfırlamada gönderim hatası
- [[2026-12-27-kodu-gitmeyen-davetli]] — gönderilemeyen davet kodu

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-19 10:20 — SMTP açıklaması ve seçenekler
- Aynı oturum, 10:24 — kullanıcının seçimi
- Aynı oturum, 12:06 — denemenin sonucu
- [Brevo ücretsiz API](https://www.brevo.com/features/email-api/), [Brevo gönderen kuralları](https://help.brevo.com/hc/en-us/articles/14925263522578-Comply-with-Gmail-Yahoo-and-Microsoft-s-requirements-for-email-senders), [Brevo IP engelleme](https://help.brevo.com/hc/en-us/articles/5740111683858-Authorize-and-block-IP-addresses-for-API-and-SMTP-security), [Resend sınırları](https://resend.com/docs/knowledge-base/account-quotas-and-limits)

---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [oturum, yetki, backend]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Oturum JWT ile değil, veritabanı kaydıyla tutulur

> Girişte rastgele bir anahtar verilir ve backend onu her istekte oturum tablosunda arar.

## Karar
- Oturum veritabanında kayıtlıdır; kayıt silinince erişim hemen kesilir.
- 30 gün kullanılmayan oturum kapanır.

Güncel hâli: [teknik mimari](../../docs/03-technical-architecture.md), 6. bölüm ve [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-06.

## Bağlam
Gereksinimler çıkışta, parola sıfırlamada, çalışan çıkarılınca ve hesap askıya alınınca oturumun hemen kapanmasını istiyor (FR-05, FR-06, FR-14, FR-61). 30 günlük süreyi agent önerdi; kullanıcı FR-06'ya eklenmesini ayrıca onayladı.

## Gerekçe
- Dört kuralı da ek bir düzen kurmadan karşılar.
- JWT'nin faydası veritabanına sormamaktır; hemen kapatma kuralı bu faydayı ortadan kaldırır.

## Vazgeçilen seçenekler
- **JWT + yenileme anahtarı:** Tek başına hemen kapanmaz, iki anahtar ve yenileme akışı gerektirir.

## Sonuçlar
- Her istekte bir küçük veritabanı sorgusu yapılır.
- Veritabanında anahtarın kendisi değil, SHA-256 özeti durur.

## Bağlantılar
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]] — hangi işlemlerin giriş istediği
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — çıkarılan çalışanın erişiminin kesilmesi
- [[2026-12-19-backend-mvc-klasor-yapisi]] — oturum filtresinin durduğu `auth/` klasörü
- [[2026-12-19-askiya-almanin-etkileri]] — askıya alınan hesabın oturumu
- [[2026-12-26-sunucu-hatasi-ve-oturum-dusmesi]] — oturum kapanınca uygulamada ne olduğu
- [[2026-12-26-ekranlar-arasi-gecisler]] — oturumun açıldığı durumlar
- [[2026-12-26-hesap-ve-oturum-ayrintilari]] — son kullanım zamanı, çıkış ve parola değişikliği

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-19 10:34 — seçenekler ve 30 gün önerisi
- Aynı oturum, 10:35 — kullanıcının seçimi
- Aynı oturum, 11:37 ve 11:39 — FR-06 değişikliğinin önerilmesi ve onayı

---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [oturum, yetki]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Sahalar girişsiz gezilir, e-posta kodla doğrulanır

> Giriş yapmayan kişi sahaları ve boş saatleri görür; kayıt ve parola sıfırlama e-postaya gelen 6 haneli kodla yapılır.

## Karar
- Saha arama, saha ayrıntısı, fiyat, yorumlar ve boş/dolu saatler girişsiz görülür; diğer işlemler giriş ister.
- E-posta doğrulama ve parola sıfırlama 6 haneli kodla yapılır; doğrulanmamış hesap giriş yapamaz.

Kuralların güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-04, FR-05 ve FR-09.

## Bağlam
Kullanıcı kodla doğrulamayı önce "şimdilik" diye kabul etti, taslağı onaylarken kesinleştirdi.

## Gerekçe
- Uygulamanın asıl faydası olan boş saatler kayıt olmadan görülür.
- Doğrulama, yanlış veya başkasına ait e-postayla hesap açılmasını önler.
- Kod yönteminde bağlantıyla uygulama açma sorunu olmaz.

## Vazgeçilen seçenekler
- **Her şeyin giriş istemesi:** Boş saate bakmak isteyen önce kaydolmak zorunda kalırdı.
- **Saatleri girişe bağlamak:** En çok merak edilen bilgi gizlenirdi.
- **Yalnız parola sıfırlama:** E-postasını yanlış yazan parolasını da sıfırlayamazdı.
- **İkisinin de olmaması:** Parolasını unutan hesabına bir daha giremezdi.

## Sonuçlar
- E-posta gönderecek bir dış servis gerekir: [[2026-12-19-e-posta-brevo]].
- Herkese açık backend adresleri ayrıca tanımlanıp test edilmelidir.

## Bağlantılar
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — aynı kod yöntemini kullanır
- [[2026-12-19-e-posta-brevo]] — kodları gönderen servis
- [[2026-12-19-veritabaninda-oturum-kaydi]] — giriş sonrası oturum
- [[2026-12-23-tamamlanmamis-kayit]] — kod girilmeden kalan kayıt
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — girişsiz kişinin ekranda gördükleri ve giriş penceresi
- [[2026-12-26-ekranlar-arasi-gecisler]] — ilk açılış ve kod doğrulanınca açılan oturum

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:33 — girişsiz gezinme
- Aynı oturum, 15:34 — kodla doğrulamanın geçici kabulü
- Aynı oturum, 22:52 — doğrulamanın kesinleşmesi

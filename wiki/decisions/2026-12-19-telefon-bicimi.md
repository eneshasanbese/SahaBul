---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [hesap, isletme]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Kişi telefonu yalnız cep, işletme telefonu sabit hat da olabilir

> Bütün telefonlar +90 ve 10 hane olarak saklanır; işletme, cep ile sabit hat arasında seçim yapar.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-01 (kişi) ve FR-11 (işletme).

## Bağlam
Gereksinimler telefonu istiyor, biçimini söylemiyordu. Kuralı kullanıcı yazdı. İşletme telefonunda önce tek alan düşünüldü, sonra "Cep telefonu" ve "Sabit hat / 0850" seçimi eklendi.

## Gerekçe
- Kullanıcı gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **İşletme telefonunu tek alanda, 2, 3, 4, 5 veya 8 ile başlatmak:** Kullanıcı türü seçtirmeyi tercih etti; 8 ile başlayanlardan yalnız 850 kaldı.

## Sonuçlar
- Numaranın kişiye ait olduğu doğrulanmaz.
- 444'lü numaralar 7 haneli olduğu için girilemez.
- Sabit hattan arayan müşteriden cep numarası istenir.
- Seçilen tür saklanmadığı için agent şunu bildirdi, kullanıcı itiraz etmedi: seçim ile numaranın uyumunu uygulama, numaranın geçerli başlangıcını backend kontrol eder; düzenleme ekranı türü numaradan çıkarır. Bu ayrıntı `docs/` içinde yazmaz.

## Bağlantılar
- [[2026-12-18-vergi-numarali-basvuru]] — işletme başvurusunun alanları
- [[2026-12-19-onay-oncesi-ve-sonrasi-sahip]] — işletme telefonunun değiştirilmesi
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — çalışanın telefonu
- [[2026-12-20-telefon-ve-vergi-numarasi-benzersiz]] — kişi telefonunun benzersizliği
- [[2026-12-25-isletme-ekranlari-kurallari]] — işletme telefonunda +90'ın görünmemesi

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 13:43 — telefon kuralı
- Aynı oturum, 13:46 — işletme telefonunda tür seçimi
- Aynı oturum, 13:50 — seçenek adı ve onay

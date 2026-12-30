---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [ilan]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-20
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# İlan sahibi kabul ettiği oyuncuyu çıkarabilir

> Çıkarma, oyuncunun vazgeçmesiyle aynı sınıra bağlıdır: maça 1 saat kalana kadar.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-53, FR-55 ve FR-72.

## Bağlam
Kabul edilen oyuncu vazgeçebiliyordu, ilan sahibi ise kabulünden dönemiyordu. Kuralı kullanıcı veri modelini incelerken ekledi.

## Gerekçe
- Kullanıcı gerekçe belirtmedi.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Yer boşalır; dolduğu için kapanmış ilan yeniden açılır.
- İlan dolma dışında bir nedenle kapandıysa ilan sahibi oyuncu çıkaramaz. Agent ekledi, kullanıcı 2026-12-27'de onayladı.
- İki taraf birbirinin telefonunu artık göremez. Aynı kuralın vazgeçen oyuncuya da uygulanmasını agent önerdi, kullanıcı onayladı.
- Çıkarılan, vazgeçen veya isteğini geri çeken oyuncu aynı ilana yeniden istek gönderemez. FR-51'in bu yorumu agent'ındır, kullanıcı onayladı.

## Bağlantılar
- [[2026-12-18-oyuncu-ilani-kurallari]] — ilanın diğer kuralları
- [[2026-12-23-ilan-kapaninca-bildirim]] — ilan kapanınca kabul edilmiş katılımlar
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — kapanmış ilanda çıkarma
- [[2026-12-30-ilan-sahibi-numaraya-dokunarak-arar]] — aynı satırdaki numaranın dokunulabilir olması

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:36 — kullanıcının kuralı
- Aynı oturum, 2026-12-20 03:50 — agent eklerinin onayı

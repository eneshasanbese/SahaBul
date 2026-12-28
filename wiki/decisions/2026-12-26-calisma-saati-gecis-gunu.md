---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [isletme, takvim, backend]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Yeni çalışma saatleri başlarken eski gece saatleri sürer

> Değişikliğin başladığı gün, önceki günün gece yarısından sonraki saatleri yeni açılışa kadar geçerlidir.

## Karar
Kural ve örnek [FR-16](../../docs/02-functional-requirements.md)'dadır. Birlikte onaylanan diğer kurallar:

- **"Bugün"ü backend belirler.** Telefonun tarihi yanlışsa veya ekran gece yarısını geçerken açıksa kayıt yanlış güne yazılmaz.
- **Geçmişte kalan başlangıç tarihi** reddedilir: "Bugün veya sonraki bir gün seç."
- **Kapatılmış saat** çalışma saati değişince silinmez; saha o saatte yeniden açılırsa saat kapalı kalır.

## Bağlam
FR-16, kapanışın ertesi günün açılışını geçmesini yasaklıyordu; yeni saatlerin başladığı gün eski saatlerle çakışırsa ne olacağı yazmıyordu. Agent boşluğu 11 numaralı prompt'u yazarken buldu, çözümü önerdi; kullanıcı "kararların uygun" dedi.

## Gerekçe
Çakışan değişiklik reddedilseydi 16:00–02:00 çalışan bir saha doğrudan 24 saate geçemezdi.

## Vazgeçilen seçenekler
- **Çakışan değişikliği reddetmek:** Yukarıdaki geçişi engellerdi.

## Sonuçlar
- Bugünün saatleri değişince, bugün oynanmış bir maç yeni saatlerin dışında kalabilir; takvim onu yine gösterir.
- Hesap [11 numaralı prompt'ta](../../docs/prompts/11-working-hours-api.md) tek yerdedir; takvim, arama, rezervasyon ve rapor onu kullanır.

## Bağlantılar
- [[2026-12-20-calisma-saati-gecmisi]] — saatlerin tarihiyle saklanması
- [[2026-12-18-dort-fiyat-ve-gece-saatleri]] — gece saatinin fiyatı
- [[2026-12-26-isletme-saha-ve-takvim-ayrintilari]] — takvimin diğer kuralları

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 16:06 — kararların bildirilmesi
- Aynı oturum, 2026-12-26 16:17 — "tamamdır kararların uygun"
- Aynı oturum, 2026-12-26 16:23 — oynanmış maçın takvimde kalması

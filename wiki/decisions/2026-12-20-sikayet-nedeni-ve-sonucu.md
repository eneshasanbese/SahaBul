---
tur: karar
durum: aktif
guncelleme: 2026-12-23
tags: [yorum, ilan, yetki]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-20
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Şikâyetin nedeni seçilir, sonucu kaydedilir

> Şikâyet eden hazır listeden neden seçer; yönetici içeriği kaldırır veya şikâyeti reddeder, kaldırılan yorum ve cevap silinmez.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-62 ve FR-63.

## Bağlam
Gereksinimlerde şikâyet edilebileceği yazıyordu; nedeni ve haksız şikâyetin nasıl kapanacağı yazmıyordu. Agent eksikleri gösterdi, kuralları kullanıcı yazdı.

## Gerekçe
- Kullanıcı ayrıca gerekçe belirtmedi.
- Agent'ın eklediği kurallar kullanıcı onayıyla girdi: aynı kişi aynı içeriği bir kez şikâyet eder; içerik kaldırılınca bekleyen bütün şikâyetleri kapanır; kaldırılan yorumun altındaki cevaplar da görünmez.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Yorumu kaldırılan oyuncu aynı rezervasyon için yenisini yazamaz.
- Şikâyet edenin o günkü adı kayıtta kalır; çalışan sonradan ayrılsa da değişmez.
- Şikâyet edene sonuç bildirimi gönderilmez; bildirim türleri arasında yoktur.

## Bağlantılar
- [[2026-12-19-saha-ve-sikayet-yetkileri]] — kimin neyi şikâyet edebildiği
- [[2026-12-18-yorum-kurallari]] — yorum ve cevap kuralları
- [[2026-12-23-ilan-kapaninca-bildirim]] — yönetici ilanı kaldırınca olanlar
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — eski kayıtlarda adın değişmemesi
- [[2026-12-26-yonetici-ekranlari-kurallari]] — şikâyetlerin listelenmesi, kapanmış ilan ve cevapların şikâyetleri
- [[2026-12-27-kullanici-ve-sikayet-ayrintilari]] — neyin şikâyet edilemediği, ikinci şikâyet

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:36 — neden, sonuç ve kaldırılan içerik
- Aynı oturum, 2026-12-20 03:50 — agent eklerinin onayı
- Aynı oturum, 2026-12-23 19:59 — şikâyet edenin adının saklanması

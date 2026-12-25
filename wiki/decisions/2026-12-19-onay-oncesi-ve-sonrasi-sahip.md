---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [yetki, isletme]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Sahip onaydan önce yalnız başvurusunu yönetir, sonra vergi numarasını değiştiremez

> İşletme ekranları onayla açılır; onaydan sonra vergi numarası dışındaki bilgiler yeniden onay istemez.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-12 ve FR-68.

## Bağlam
Onaysız işletmenin oyunculara görünmeyeceği belliydi; sahibin bu sürede ne yapabileceği ve onaylı bilgiyi değiştirip değiştiremeyeceği yazmıyordu.

## Gerekçe
- Onaylanmamış kişi uygulama adına davet e-postası gönderemez.
- Tek kural olduğu için testi kolaydır.
- Vergi numarası kilitlenince onaylanan işletmenin kimliği sabit kalır, yöneticiye yeni iş çıkmaz.

## Vazgeçilen seçenekler
- **Onaydan önce sahaları hazırlamak:** Hangi işlemin onay istediği satır satır kontrol edilirdi.
- **Görünmemek dışında sınır koymamak:** Doğrulanmamış kişi davet gönderebilirdi.
- **Yalnız telefonu değiştirebilmek:** Adresteki yazım hatası düzeltilemezdi.
- **Her değişikliği onaya göndermek:** Ek kayıt, ekran ve bildirim gerekirdi.

## Sonuçlar
- Sahalar onaydan sonra girilir; yayına çıkmak biraz gecikir.
- Sahip adı veya adresi yanıltıcı biçimde değiştirebilir; karşılığı askıya almadır.

## Bağlantılar
- [[2026-12-18-roller-ve-isletme-onayi]] — işletme onayı kararı
- [[2026-12-18-vergi-numarali-basvuru]] — vergi numarasının istenme nedeni
- [[2026-12-19-telefon-bicimi]] — işletme telefonunun biçimi
- [[2026-12-25-isletme-ekranlari-kurallari]] — karar bekleyen başvurunun değiştirilememesi
- [[2026-12-26-yonetici-ekranlari-kurallari]] — onayın geri alınamaması

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 12:49 — onay öncesi
- Aynı oturum, 12:50 — onay sonrası bilgi değişikliği

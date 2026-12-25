---
tur: karar
durum: aktif
guncelleme: 2026-12-24
tags: [yetki, saha, yorum]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Çalışan çalışma saatini değiştirir ve yorum şikâyet eder, saha ekleyemez

> Saha ekleme ve yayından kaldırma yalnız sahiptedir; çalışma saati ve kendi işletmesindeki yorumları şikâyet etme çalışana da açıktır.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-15, FR-16 ve FR-62; tamamı [yetkilendirme dokümanı](../../docs/06-authentication-authorization.md), 3. bölümdeki tabloda.

## Bağlam
Gereksinimler bu işlemleri hangi rolün yapacağını açık yazmıyordu. Şikâyette agent yalnız oyuncu ve sahibi önerdi, kullanıcı çalışanı da ekledi.

## Gerekçe
- Çalışma saati takvim işinin parçasıdır.
- Saha eklemek ve yayından kaldırmak işletmenin ne sattığını belirler.
- Sahip yorum silemediği için haksız yoruma karşı yolu şikâyettir. Çalışanın eklenmesi için kullanıcı ayrıca gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **Saha işlemlerinin hepsini çalışana açmak:** Çalışan bir sahayı tek başına satıştan çekebilirdi.
- **Çalışma saatini de sahipte tutmak:** Bir günlük saat değişikliği için bile sahip gerekirdi.
- **Şikâyeti yalnız oyuncuya açmak:** Sahibin hakaret içeren yoruma karşı yolu olmazdı.

## Sonuçlar
- Aynı yorum için birden çok şikâyet gelebilir.

## Bağlantılar
- [[2026-12-18-roller-ve-isletme-onayi]] — rollerin ayrımı
- [[2026-12-18-yorum-kurallari]] — sahibin yorum silememesi
- [[2026-12-20-sikayet-nedeni-ve-sonucu]] — şikâyetin nedeni ve sonucu
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — kimsenin kendi yazdığını şikâyet edememesi
- [[2026-12-25-isletme-ekranlari-kurallari]] — yeni sahanın yayında başlamaması

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 12:58 — şikâyet yetkisi
- Aynı oturum, 13:01 — saha yetkileri

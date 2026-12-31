---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [yonetim, sikayet, arayuz]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Kullanıcı yönetimi ve şikâyet ayrıntıları

> Askıda dolmuş ilan da kapanır, görülmeyen içerik şikâyet edilemez; yönetici ekranlarının küçük kuralları netleşti.

## Karar
Kurallar [FR-62 ve FR-71](../../docs/02-functional-requirements.md)'de; ekranlar [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 9, 14, 23 ve 24'te, kalanı 32–35 numaralı prompt'lardadır.

**Askıya alma (32, 34)**
- Oyuncunun dolmuş ilanı da kapanır; kapanmasa biri vazgeçince askıdaki kişinin ilanı yeniden açılırdı.
- Yönetici hesabını askıya alma isteği "kayıt yok" cevabı alır.
- Aynı işlem iki kez gelirse hata çıkmaz, ilk askı tarihi korunur.
- Askıya alınan oyuncunun ödemesi bekleyen saati hemen bırakılmaz, süresi dolunca boşalır.

**Şikâyet etme (33, 35)**
- Kişinin göremediği veya kaldırılmış içerik şikâyet edilemez. Kapanmış ilanı yalnız ona istek göndermiş oyuncu şikâyet edebilir.
- İkinci şikâyet hata vermez, yeni kayıt açılmaz; ilk şikâyet reddedilmiş olsa da böyledir.
- Şikâyet ederken içerik kaldırılırsa pencere kapanır ve "İçerik kaldırıldığı için şikâyet edilemez." yazar.
- Kaldırılan ilanda bayrak yalnız ilanı önceden şikâyet etmiş kişide durur.
- İlanı kaldırılan oyuncu, süre varsa aynı rezervasyona yeni ilan açabilir.

**Yönetici ekranları (34, 35)**
- Sonuçlanmış şikâyete yeniden işlem yapılırsa "Bu şikâyet zaten sonuçlanmış." yazar. Açılan sonuçlanmış şikâyet düğmesiz görünür, pencere kapanınca listeden kalkar.
- Hata alıp pencere kapatılınca liste yenilenir, çünkü işlem kaydolmuş olabilir.
- İki liste yüklenirken dört boş kart görünür. Hiç kullanıcı yoksa "Henüz kullanıcı yok" yazar.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde bunların onaylanmış sayılacağı söylenince "Onaylıyorum" dedi. Özette, ilanı kaldırılan oyuncunun yeni ilan açabilmesi ayrıca gösterildi.

## Gerekçe
Agent'ın yazdığı gerekçeler maddelerin içindedir; diğerleri için gerekçe yazılmadı.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Denemede, aynı anda yapılan başka bir işlemin askıyı etkisiz bıraktığı üç hata çıktı. Ortak kilit kuralı [mimarinin](../../docs/03-technical-architecture.md) 7. bölümüne, testleri 06, 26 ve 30'a yazıldı.
- Arama veya filtre değişince liste eski kaydırma yerinden açılıyordu; 05 düzeltildi.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-19-askiya-almanin-etkileri]] — askının temel etkileri
- [[2026-12-20-sikayet-nedeni-ve-sonucu]] — şikâyetin temel kuralları
- [[2026-12-26-yonetici-ekranlari-kurallari]] — yönetici ekranlarının önceki kuralları
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — kapanan ilanın yerine yenisinin açılması
- [[2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari]] — kullanıcı ekranının kod yazılırken netleşen ayrıntıları
- [[2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari]] — şikâyet ekranlarının kod yazılırken netleşen ayrıntıları

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 17:24 — 32'nin kararları
- Aynı oturum, 2026-12-27 18:00 — 33'ün kararları
- Aynı oturum, 2026-12-27 18:21 ve 18:52 — 34 ve 35'in kararları
- Aynı oturum, 2026-12-28 21:47 — toplu onay

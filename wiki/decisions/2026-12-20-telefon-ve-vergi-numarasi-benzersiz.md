---
tur: karar
durum: aktif
guncelleme: 2026-12-23
tags: [hesap, isletme, veritabani]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-20
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Kişi telefonu ve vergi numarası benzersizdir

> Aynı telefonla ikinci hesap, aynı vergi numarasıyla ikinci işletme açılamaz; işletme ve müşteri telefonu tekrar edebilir.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-01, FR-08, FR-11 ve FR-30.

- E-postası doğrulanmamış kişinin numarası dolu sayılmaz.
- Reddedilmiş başvurunun vergi numarası dolu sayılmaz.

## Bağlam
O güne kadar yalnız e-posta benzersizdi. Kullanıcı telefonun da benzersiz olmasını istedi ve önceki telefon kararıyla çelişip çelişmediğini sordu; o karar yalnız numaranın biçimini belirliyordu, çelişki çıkmadı.

## Gerekçe
- Kullanıcı benzersizlik için ayrıca gerekçe belirtmedi.
- Doğrulanmamış kişinin sayılmamasını agent önerdi, kullanıcı onayladı: yoksa yarım kalan bir kayıt numarayı kilitlerdi.

## Vazgeçilen seçenekler
- **Yalnız e-postanın benzersiz kalması:** Önceki durumdu, kullanıcı değiştirdi.

## Sonuçlar
- Numaranın sahibi doğrulanmadığı için biri başkasının numarasıyla kaydolursa gerçek sahibi kaydolamaz. Agent bunu bildirdi, kullanıcı kararını değiştirmedi.
- Pasif ve askıdaki hesabın numarası dolu sayılır.
- Vergi numarasının uzunluğu 30 haneye kadar serbesttir; gerçekliğini yine yönetici elle kontrol eder.

## Bağlantılar
- [[2026-12-19-telefon-bicimi]] — numaranın biçimi
- [[2026-12-18-vergi-numarali-basvuru]] — vergi numarasının istenme nedeni
- [[2026-12-23-tamamlanmamis-kayit]] — numara kontrolünün kayıttaki yeri
- [[2026-12-20-veri-modeli-24-tablo]] — benzersiz indekslerin durduğu model
- [[2026-12-24-hesap-ekranlari-kurallari]] — telefon değiştirirken çıkan hata

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-19 22:13 — telefonun benzersiz olması isteği
- Aynı oturum, 2026-12-20 03:36 — telefon ve vergi numarası kuralları
- Aynı oturum, 2026-12-20 03:50 — agent eklerinin onayı

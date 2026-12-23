---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [yetki, kapsam]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# İşletme başvurusu vergi numarasıyla yapılır, belge sonraya kaldı

> Başvuruda işletme bilgileri ve vergi numarası istenir; belge yükleme sonraki sürümdedir.

## Karar
İlk sürümde belge yüklenmez. Güncel alan listesi: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-11; ertelenenler 14. bölümdedir.

## Bağlam
Kullanıcı önce vergi numarasıyla başlanmasını, belge yüklemeye sonra geçilebilmesini istedi. Taslağı onaylarken belge yüklemenin şu an olmayacağını netleştirdi.

## Gerekçe
- Vergi numarası yöneticiye başvuruyu kontrol etmek için bir dayanak verir.
- Belgenin gizli saklanması ve yalnız yöneticiye gösterilmesi ek iş çıkarırdı.

## Vazgeçilen seçenekler
- **Belge yükleme:** Vazgeçilmedi, ertelendi.
- **Yalnız ad, telefon ve adres:** Gerçek işletmeyi sahtesinden ayıracak dayanak neredeyse kalmazdı.

## Sonuçlar
- Vergi numarasının gerçekliği otomatik doğrulanmaz, yönetici elle kontrol eder.
- Testte uydurma numara kullanılır.

## Bağlantılar
- [[2026-12-18-roller-ve-isletme-onayi]] — yönetici onayı kararı
- [[2026-12-18-il-ilce-aramasi]] — başvurudaki il ve ilçenin kullanıldığı arama
- [[2026-12-19-onay-oncesi-ve-sonrasi-sahip]] — vergi numarasının onaydan sonra kilitlenmesi
- [[2026-12-19-telefon-bicimi]] — başvurudaki telefonun biçimi
- [[2026-12-20-telefon-ve-vergi-numarasi-benzersiz]] — aynı numarayla ikinci başvuru

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:57 — kullanıcının cevabı
- Aynı oturum, 22:52 — belge yüklemenin ertelenmesi

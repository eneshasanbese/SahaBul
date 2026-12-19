---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [yetki, roller]
kaynak:
  - wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.2026-12-18.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/01-project-overview.md
---

# Dört rol var, işletmeler yönetici onayıyla katılır

> Roller oyuncu, işletme sahibi, çalışan ve sistem yöneticisidir; işletme onaylanmadan yayına çıkmaz.

## Karar
- İşletme başvurur, sistem yöneticisi onaylar veya reddeder.
- Çalışan, sahipten ayrı bir roldür ve rezervasyon iptal edebilir. Rollerin güncel yetkileri: [proje tanımı](../../docs/01-project-overview.md), 3. bölüm.

## Bağlam
İşletmede telefona çoğu zaman sahip değil, tesiste duran çalışan bakar.

## Gerekçe
- Onay adımı, var olmayan veya başkasına ait bir sahanın yayına çıkmasını önler.
- Tek hesap olsaydı sahip parolasını çalışanla paylaşırdı ve işlemi kimin yaptığı anlaşılmazdı.
- Kullanıcıya göre çalışan iptal edebilmelidir, çünkü sahip yerine dükkâna o bakar.

## Vazgeçilen seçenekler
- **İşletmeleri yalnız yöneticinin eklemesi:** Her işletme için elle iş çıkarır.
- **Onaysız yayın:** Sahte kayıtlara açıktır.
- **Tek işletme hesabı:** Parola paylaşımına yol açar.

## Sonuçlar
- Fiyat, işletme bilgileri, çalışan yönetimi ve raporlar yalnız sahiptedir. Bu ayrımı agent önerdi, kullanıcı proje tanımını onaylarken kabul etti.

## Bağlantılar
- [[2026-12-18-takvim-ve-aninda-rezervasyon]] — çalışanın takvim görevi
- [[2026-12-18-yorum-kurallari]] — sahibin ve yöneticinin yorum yetkileri
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — çalışan hesabının açılması
- [[2026-12-18-vergi-numarali-basvuru]] — başvuruda istenen bilgiler
- [[2026-12-19-yonetici-rezervasyon-iptali]] — yöneticiye eklenen yetki
- [[2026-12-19-tek-yonetici-hesabi]] — yönetici hesabının sayısı
- [[2026-12-19-onay-oncesi-ve-sonrasi-sahip]] — onayın sahibin yetkisine etkisi
- [[2026-12-19-saha-ve-sikayet-yetkileri]] — sahip ve çalışan ayrımının ayrıntıları

## Kaynaklar
- Oturum `aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de`, 2026-12-18 14:21 — işletme onayı
- Aynı oturum, 14:25 — çalışan rolü ve iptal yetkisi
- Aynı oturum, 14:50 — proje tanımının onayı

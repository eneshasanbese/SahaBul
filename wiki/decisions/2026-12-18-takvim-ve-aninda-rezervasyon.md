---
tur: karar
durum: aktif
guncelleme: 2026-12-18
tags: [rezervasyon, kapsam]
kaynak:
  - wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.2026-12-18.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/01-project-overview.md
---

# Takvimi işletme yönetir, rezervasyon onay beklemeden kesinleşir

> Telefonla gelen rezervasyonu da işletme takvime girer; uygulamadan yapılan rezervasyon işletme onayı beklemez.

## Karar
- İşletme bütün takvimini uygulamadan yönetir.
- Uygulamadan yapılan rezervasyon için işletme onayı gerekmez. Kuralların güncel hâli: [proje tanımı](../../docs/01-project-overview.md), 4. bölüm.

## Bağlam
Kullanıcının amacı, oyuncunun boş saatleri aramadan görmesi ve saha kiralarken karşı tarafa bağımlı kalmamasıdır. Uygulama çıktıktan sonra da telefonla rezervasyon alınacağı için iki kanalın çakışmasını önleyecek bir kural gerekiyordu.

## Gerekçe
- Telefonla verilen saat sisteme girilmezse uygulama onu boş gösterir ve aynı saat iki kez satılır.
- İşletme onayı beklemek, telefonda beklemenin yerine uygulamada beklemeyi koyardı.

## Vazgeçilen seçenekler
- **Rezervasyonun yalnız uygulamadan yapılması:** İşletmelerin telefonu bırakması gerçekçi değil.
- **Uygulamaya ayrılmış saatler:** Oyuncu sahanın bütün boş saatlerini göremezdi.
- **İşletme onaylı rezervasyon:** Oyuncuyu bekletir; cevap gelmezse ek süre kuralı gerekir.
- **Anında veya onaylı çalışmayı işletmenin seçmesi:** İki ayrı akışın yazılması ve test edilmesi gerekir.

## Sonuçlar
- Takvimin doğruluğu, işletmenin telefon rezervasyonlarını düzenli girmesine bağlıdır. Çalışan rolünün gerekçesi de budur.
- Ödeme sonradan eklendiği için rezervasyon, başarılı ödemeyle kesinleşir.

## Bağlantılar
- [[2026-12-18-roller-ve-isletme-onayi]] — takvimi kimin yönettiği
- [[2026-12-18-uygulamadan-odeme-iyzico-sandbox]] — kesinleşmeyi ödemeye bağlayan karar
- [[2026-12-18-bir-saatlik-tek-dilim]] — takvimin dilim süresi
- [[2026-12-18-dolu-saat-kapatilamaz]] — takvim değişikliğinin sınırı

## Kaynaklar
- Oturum `aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de`, 2026-12-18 14:17 — uygulamanın amacı
- Aynı oturum, 14:19 — takvimi işletmenin yönetmesi
- Aynı oturum, 14:20 — anında kesinleşme

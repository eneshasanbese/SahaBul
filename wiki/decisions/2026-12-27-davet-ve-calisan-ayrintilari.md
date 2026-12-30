---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [calisan, bildirim, arayuz]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27-2.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Davet ve çalışan ayrıntıları

> Davet en çok 10 kişiye gider; rolü değişen kişi yalnız yeni rolünün bildirimlerini görür.

## Karar
Kurallar [FR-13, FR-57 ve FR-67](../../docs/02-functional-requirements.md)'de; e-posta metni [mimarinin](../../docs/03-technical-architecture.md) 10. bölümünde, ekranlar [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 4 ve 20'de, kalanı 30 ve 31 numaralı prompt'lardadır.

- **Sınır:** Bir davette en çok 10 kişi olur.
- **Kabule engel olanlar:** Ayrılmış saat ve katılacağı maç da engeldir; başlamış maç engel olmaz.
- **Bildirimler:** Rolü değişen kişi yalnız yeni rolünün bildirimlerini görür. Oyuncuya dönünce eskileri geri gelir.
- **Gizlilik:** Davet edilenin sahip, yönetici veya başka işletmenin çalışanı olduğu davet eden sahibe söylenmez.
- **Ad:** Yeni hesap davette yazan adla açılır.
- **Davetin durumu işlem sırasında değiştiyse** pencere kapanır, liste yenilenir ve "Davetin durumu değişti." çıkar.
- **Bağlantı koparsa:** Aynı davet iki kez açılmaz. Yeni kod gönderirken pencere kapanır, "Yeniden dene" şeritte çıkar. Kabul aslında tamamlandıysa yeniden denemede yazılan parolayla oturum açılır.
- **Kabul sürerken** ekrandan çıkılmaz. Uygulama kapanırsa davet kodu saklanmaz.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde bunların onaylanmış sayılacağı söylenince "evet, hepsini onaylıyorum" dedi.

## Gerekçe
Agent teslim mesajında ayrıca gerekçe yazmadı.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Kişi o anda çalışan oluyorsa saat ayırması ve istek göndermesi engellenir; 18 ve 27 buna göre değişti.
- Kodu gönderilemeyen kişinin kuralını kullanıcı değiştirdi: [[2026-12-27-kodu-gitmeyen-davetli]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — davetin temel kuralları
- [[2026-12-26-davet-ekrani-iki-adim]] — davet ekranının adımları
- [[2026-12-26-bildirim-okundu-kurali]] — bildirimlerin okunması
- [[2026-12-27-davet-kabul-engelleri]] — kabul edemeyen kişinin gördüğü yazılar
- [[2026-12-27-kodu-gitmeyen-davetli]] — e-postası gitmeyen kişi
- [[2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari]] — kod yazılırken netleşen ayrıntılar

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-27 14:56 — 30'un kararları
- Aynı oturum, 2026-12-27 15:19 — 31'in kararları
- Aynı oturum, 2026-12-27 16:25 — toplu onay

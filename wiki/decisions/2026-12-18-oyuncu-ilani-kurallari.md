---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [ilan, kapsam]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Oyuncu ilanının kuralları

> İlanda birden çok aranan oyuncu satırı olur, kimin katılacağını ilan sahibi seçer, telefon yalnız kabulden sonra görünür.

## Karar
- **İçerik:** Her satırda sayı, mevki, seviye ve kişi başı ücret vardır; ücret yalnız bilgidir.
- **Seçim:** İstekler geliş sırasıyla listelenir, sahip istediğini seçer. Otomatik kabul yoktur.
- **İletişim:** Telefon numaraları, istek kabul edilince yalnız iki tarafa görünür.
- **Süreler:** Vazgeçme maça 1 saat, ilan maça 30 dakika kalana kadar açıktır. O anda cevaplanmamış istekler düşer.
- **Bekleyen istekler:** Oyuncu isteğini geri çekebilir. İlan dolunca istekler bekler, çünkü biri vazgeçerse yer açılır.

Kuralların güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-48 – FR-55.

## Bağlam
- Agent vazgeçmenin ve ilanın maç başlayana kadar sürmesini önerdi; 1 saat ve 30 dakika sınırlarını kullanıcı koydu.
- Taslakta ilan tek mevki içeriyordu; "1 kaleci, 1 forvet" gibi satırları kullanıcı istedi.
- Kullanıcı bekleyen isteklerin kuyruk olup olmadığını sorunca seçim kuralı açık yazıldı ve isteği geri çekme eklendi.

## Gerekçe
- Mesajlaşma kapsam dışı olduğu için iki tarafın haberleşmesi telefonla olur; numara tanınmayan kişilere açılmaz.
- Ayrı alanlar ilanların mevki ve seviyeye göre filtrelenmesini sağlar.

## Vazgeçilen seçenekler
- **Yalnız sayı ve not:** Filtrelenemezdi.
- **Ücretin uygulamadan ödenmesi:** Para aktarımı ve ayrı iade kuralları gerektirirdi.
- **Telefonu hiç paylaşmamak veya ilanda herkese açmak:** İlki haberleşmeyi engeller, ikincisi numarayı yabancılara açardı.
- **Vazgeçmenin olmaması:** Boşalan yer ilanda görünmezdi.

## Sonuçlar
- Son 1 saatte kabul edilen oyuncu vazgeçemez; istek gönderirken uyarılır.
- Veri modelinde ilan ile aranan oyuncu satırları ayrı tutulmalıdır.

## Bağlantılar
- [[2026-12-18-kapsama-oyuncu-bulma-eklendi]] — özelliğin kapsama girmesi
- [[2026-12-18-firebase-yalniz-bildirim]] — istek ve kabul bildirimleri
- [[2026-12-19-askiya-almanin-etkileri]] — askıdaki oyuncunun ilanı
- [[2026-12-20-kabul-edilen-oyuncuyu-cikarma]] — ilan sahibinin oyuncuyu çıkarması
- [[2026-12-23-ilan-kapaninca-bildirim]] — ilan kapanınca giden bildirim
- [[2026-12-25-oyuncu-ekranlari-kurallari]] — satır ve kişi sınırı, ücretsiz ilan, ilanı açanın adı
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — kapanan ilanın yerine yenisi, süreler ve sıralama

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:18 — içerik
- Aynı oturum, 15:19 — telefon paylaşımı
- Aynı oturum, 15:32 — 1 saat ve 30 dakika sınırları
- Aynı oturum, 22:52 — çok satırlı ilan ve isteklerin düşmesi
- Aynı oturum, 22:58 ve 22:59 — seçim kuralı ve geri çekme

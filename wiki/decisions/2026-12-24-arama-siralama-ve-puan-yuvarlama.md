---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [arayuz, backend]
kaynak:
  - wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Ad araması Türkçe harf kuralıyla, sıra puana göre, ortalama tek ondalık

> Ad araması büyük-küçük harfe bakmaz ve Türkçe kurala uyar; sonuçlar puana ve belli eşitlik kurallarına göre dizilir; ortalama puan 4,65 → 4,7 diye yuvarlanır.

## Karar
Kurallar [FR-22 ve FR-46](../../docs/02-functional-requirements.md)'da; 0,4 saniyelik bekleme [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md), Ekran 7'de.

- Yazılan metin adın herhangi bir yerinde geçebilir. İki taraf da Türkçe kurala göre küçük harfe çevrilir ("I" → "ı", "İ" → "i"); baştaki ve sondaki boşluk atılır.
- Arama, yazmayı bıraktıktan 0,4 saniye sonra yapılır.
- Sıra: ortalama puan, yorum sayısı, işletme adı, saha adı, önce eklenen saha. Puanı olmayanlar sonda. Alfabe Türk alfabesidir.
- Ortalama virgülden sonra tek haneye yuvarlanır; gösterim, sıralama ve puan filtresi bu değeri kullanır.

## Bağlam
Kullanıcı puana göre sıralamayı kabul etti; agent yorum sayısı ve işletme adı eşitlik kurallarını ekleyip bildirdi. Kullanıcının "her bilgisayarda aynı" vurgusundan sonra agent harf kuralını, beklemeyi ve yuvarlamayı önerdi; kullanıcı "önerdiğin gibi yaz" dedi. Saha adı ve eklenme sırası yazılırken eklendi ve bildirildi.

## Gerekçe
- Liste sayfa sayfa yüklendiği için sıranın her seferinde aynı çıkması gerekir.

## Vazgeçilen seçenekler
- **Ortalamada küsuratı atmak:** Agent'ın ilk yazdığı yıldız kuralıydı; yerine yuvarlanmış ortalamanın tam kısmı geçti.

## Sonuçlar
- Veritabanında PostgreSQL'in `tr-x-icu` harf sırası kullanılır: [[2026-12-26-teknik-altyapi-ayrintilari]]. Yerelde çalıştı, Neon'da denenmedi: [[acik-kararlar]].
- Bu kurala göre "IST" yazan kişi İstanbul'u bulamaz; "ist" veya "İST" yazan bulur.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — veritabanında Türkçe sıralamanın doğrulanması
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — sıralamanın kabul edildiği ekran kararları
- [[2026-12-24-simge-tablosu-ve-yazim-bicimleri]] — puanın yazılışı
- [[2026-12-24-baglanti-hatasi-ve-secim-pencereleri]] — aynı harf kuralının il ve ilçe aramasında kullanılması
- [[2026-12-18-il-ilce-aramasi]] — aramanın önceki kararı
- [[2026-12-26-teknik-altyapi-ayrintilari]] — seçilen harf sırası

## Kaynaklar
- Oturum `1fe9ef95-7618-4b21-bf71-33dcb2a0e007`, 2026-12-24 19:04 — "evet öyle kalsın" ve eşitlik kuralları
- Aynı oturum, 2026-12-24 19:19 — harf kuralı, bekleme ve yuvarlama önerisi
- Aynı oturum, 2026-12-24 19:27 — "evet önerdiğin gibi yaz"
- Aynı oturum, 2026-12-24 19:49 — saha adı ve eklenme sırasının bildirilmesi
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 13:04 — harf sırasının seçilmesi

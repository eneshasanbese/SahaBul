---
tur: ders
durum: tamamlandi
guncelleme: 2026-12-31
tags: [pdd, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
  - wiki/raw/sessions/cade9c1d-c0db-4df9-9ae8-5a7c838e5243.2026-12-30.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-4.jsonl
---

# Prompt yazılırken geçici projede denenir

> Doğru görünen prompt çalışmayabilir; hataya açık parça depo dışında kurulup denenince hata prompt'a girmeden çıkar.

## Belirti
00–12 yazılırken denemeler, dokümandan okununca görünmeyen hatalar buldu:
- Firebase'in getirdiği bir parça yüzünden API, JSON yanında XML de kabul ediyordu.
- Firebase ayarı eklenince 03'teki Docker imajı derlenemiyordu.
- Parametre adı iki sınıfta farklı yazılınca yöneticinin liste isteği reddediliyordu.
- Liste devamı yüklenirken arka plandaki yenileme başarısız olursa "yükleniyor" işareti takılı kalıyordu.
- 05'in test ayarı, 04'ün bağlantı testlerini bozuyordu.

13–31 yazılırken testlerin kendisi de denendi: kurallar tek tek bilerek bozuldu. Testler geçtiği hâlde 16, 17, 21, 24, 28, 29, 30 ve 31'de bazı bozmalar ilk seferde yakalanmadı.

32–39'da da denemeler yalnız yazılan prompt'ta değil, öncekilerde de hata buldu:
- Ad değiştirmek veya daveti kabul etmek, o sırada verilen askıyı siliyordu (06, 30).
- Arama değişince liste eski kaydırma yerinden açılıyordu (05).
- Yatay tablette listeli ekranlar genişlik sınırını aşıyordu (05).
- Uygulama öne gelince yenileme eklenince takvim penceresi eski saatlerle kapanıyordu (16).

Kod aşamasında aynı yöntem sürdü: 04, 05 ve 07'de 270 kural bozuldu, 24'ü ilk seferde yakalanmadı. 22'si için test eklendi veya güçlendirildi. Kalan ikisinde bozulan satır gereksizdi, silindi.

13–16 ve 20–22'de 353 kural daha bozuldu, 30'u ilk seferde yakalanmadı. 21'i için test güçlendirildi, 8'i gereksiz koddu ve silindi, biri backend'in cevabına göre sonucu değiştirmiyordu.

23, 25, 28, 29, 31 ve 34'te 486 kural bozuldu, 16'sı ilk seferde yakalanmadı. 11'i için test eklendi veya güçlendirildi, 3'ü gereksiz koddu ve silindi, birini `flutter analyze` yakalıyor. Kalan biri, ekran kapanınca yapılan bellek temizliği; onu sınayan test yok.

35, 37 ve 38'de 253 kural daha bozuldu, 3'ü ilk seferde yakalanmadı; üçü için de test güçlendirildi.

38'de testler bir kez takıldı: uygulama açılışta Firebase'i beklemeye başlayınca, uygulamayı baştan açan eski test hiç bitmedi.

## Kök neden
Hataların çoğu tek bir prompt'ta değil, iki prompt'un veya bir kütüphanenin birleştiği yerdeydi.

Yakalanmayan bozmalarda ise test, kuralı gerçekten sınamıyordu. 07 ve 22'den örnekler:
- "Yeni adım en üstten açılır" testi, içeriğin sığdığı bir ekranda koşuyordu; kaydırma yeri hiç fark etmiyordu.
- Beklenti bir `ChangeNotifier` dinleyicisinin içindeydi; dinleyicideki hata yutulduğu için test düşmüyordu.
- Ödeme ekranının kısa ekran testi, klavyeyi sınıra ulaşmayacak kadar alçak açıyordu.
- "Yeniden sor"a yalnız bir kez dokunuluyordu; iki hızlı dokunuşun iki istek göndereceği görünmüyordu.

Takılan testte Firebase'in Android tarafı yoktu. Cevap gelmeyen istek hata da vermediği için uygulama açılışta sonsuza kadar bekliyordu.

## Çözüm
Her hatanın çözümü ilgili prompt'a yazıldı; önceki prompt'u ilgilendirenler orada düzeltildi. Yakalanmayan her kural için test güçlendirildi. Takılan testte Firebase'e sahte cevap verildi.

## Önlem
- Sıradaki prompt, önceki prompt'ların denemesinin üstüne kurulur; böylece birleşme hataları da görünür.
- Testler geçince önemli kurallar bilerek bozulur; yakalanmayan kuralın testi güçlendirilir. Bozulan satır hiçbir şeyi değiştirmiyorsa gereksizdir, silinir.
- Dinleyicide beklenti yazılmaz; bildirimler sayılır, sonuç dışarıda kontrol edilir.
- Açılışa beklenen yeni bir servis eklenince, uygulamayı baştan açan testte o servise de sahte cevap verilir.
- Docker kapalıysa PostgreSQL geçici klasörden, ayrı bir portta çalıştırılır; kullanıcının veritabanına dokunulmaz.
- Bütün ekranları ve bütün yetkileri birlikte sınayan test, tek ekranın testinin göremediği hatayı bulur.
- Denenmeyen kısım raporda açıkça söylenir ve prompt'a kabul kriteri olarak yazılır.
- Deneme `backend/` ve `mobile/` dışında kalır.

## Bağlantılar
- [[2026-12-26-once-promptlar-sonra-kod]] — kodun sona kaldığı karar
- [[turkce-dil-ayari-kutuphaneyi-bozar]] — denemede çıkan ayrı ders
- [[dokuman-tutarlilik-kontrolu]] — dokümanı okuyarak yapılan kontrol
- [[sonuc-kontrol-edilmeden-dogru-sayilmaz]] — deneme sonucunun kendisinin kontrolü
- [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]] — 13–16 ve 20–22'de aynı yöntem
- [[2026-12-29-mobil-temel-ve-hesap-oturumu]] — 23–38'de aynı yöntem

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 13:14 — XML
- Aynı oturum, 2026-12-26 13:43 ve 14:19 — yükleniyor işareti, test ayarı
- Aynı oturum, 2026-12-26 14:34 — Docker imajı
- Aynı oturum, 2026-12-26 15:08 — parametre adı
- Aynı oturum, 2026-12-26 20:59 – 2026-12-27 15:19 — yakalanmayan bozmalar
- Aynı oturum, 2026-12-27 11:57 — geçici PostgreSQL
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 17:24, 18:52 ve 2026-12-28 00:01 — 32, 35 ve 39'da önceki prompt'larda bulunan hatalar
- Aynı oturum, 2026-12-28 21:43 — takvim penceresi
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-28 23:45, 2026-12-29 02:58 ve 10:23 — 04, 05 ve 07'de bozulan kurallar
- Aynı oturum, 2026-12-29 10:18 – 10:21 — kuralı sınamayan iki test
- Oturum `cade9c1d-c0db-4df9-9ae8-5a7c838e5243`, 2026-12-30 14:15 – 17:26 — 13–16 ve 20–22'de bozulan kurallar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-30 19:05 – 2026-12-31 00:53 — 23, 25, 28, 29, 31 ve 34'te bozulan kurallar
- Aynı oturum, 2026-12-31 19:26 – 20:55 — 35, 37 ve 38'de bozulan kurallar, takılan test

---
tur: karar
durum: aktif
guncelleme: 2026-12-24
tags: [arayuz, pdd]
kaynak:
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Arayüz beş parçada, çizilip onaylanarak yazılır

> Her parça iki temada çizilir, kullanıcı onaylayınca bileşenleri sırasıyla docs/05'e yazılır.

## Karar
- Parçalar: 1 Hesap (6 ekran), 2 Saha gezme (3), 3 Oyuncu (6), 4 İşletme (6), 5 Yönetici (3).
- Her parça tek HTML sayfasında, açık ve karanlık temada; yükleniyor, hata, boş ve role göre değişen hâlleriyle çizilir.
- Ortak parçalar [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 3. bölümünde ölçüleriyle bir kez tanımlanır. Her ekranın bölümü bu bileşenleri yukarıdan aşağıya, içlerindeki yazılarla sıralar.

## Bağlam
Kullanıcının amacı, dokümanları okuyan başka bir yapay zekânın aynı ekranları, veritabanını ve işlemleri kurabilmesi. Agent önce yalnız ekran listesi yazmayı önerdi; kullanıcı her ekranın içeriğinin de yazılmasını istedi. Agent rengi erken seçmek için önce dört ekran çizmeyi önerdi; kullanıcı beş parçayı sırayla yapmayı seçti. Sonra ortak bileşenlerin bir kez tanımlanıp ekranlarda sırayla listelenmesini kullanıcı istedi.

## Gerekçe
- Görerek karar vermek uzun metin okumaktan kolay.
- Çizimler uygulamanın gerçek görünümüdür; Flutter ile aynısı yazılır. Değişiklik çizimde ucuzdur.
- Ölçüler tek yerde olunca ekranlar tutarlı kalır.

## Vazgeçilen seçenekler
- **Yalnız ekran listesi:** Başka yapay zekâ ekranın içini tahmin ederdi.
- **Önce dört örnek ekran:** Kullanıcı parça parça ilerlemeyi seçti.
- **Taslakları ayrı bir uygulamada başka yapay zekâya çizdirmek:** Yeni sohbet kararları göremez; burada çizildi.

## Sonuçlar
- 1. parça tamamlandı. Çizim alan ve satır yüksekliğini 46 ve 45 gösteriyordu; dokunma ölçüsü için dokümana 48 yazıldı.
- Çizim dosyaları geçici klasörde; silinirse dokümandaki ölçülerden yeniden üretilir.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-24-yirmi-dort-ekran]] — parçalara bölünen ekran listesi
- [[2026-12-24-tema-yazi-tipi-ve-simgeler]] — parçalarda kullanılan görünüm
- [[2026-12-24-hesap-ekranlari-kurallari]] — 1. parçada çıkan kurallar
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — 2. parçada çıkan kurallar
- [[2026-12-25-oyuncu-ekranlari-kurallari]] — 3. parçada çıkan kurallar
- [[cizimde-yeni-icerik-az-tutulur]] — çizimde yeni içeriğin sınırı
- [[uygulamada-yazilan-dokuman-depoya-alinir]] — yazılan dokümanın depoya alınması
- [[2026-12-25-isletme-ekranlari-kurallari]] — 4. parçada çıkan kurallar
- [[2026-12-26-yonetici-ekranlari-kurallari]] — 5. parçada çıkan kurallar

## Kaynaklar
- Oturum `2fe311e0-54ae-48cc-8552-e1eefb569728`, 2026-12-24 10:55 — her ekranın içeriğinin yazılması
- Aynı oturum, 2026-12-24 11:05 — beş parçanın sırayla yapılması
- Aynı oturum, 2026-12-24 15:12 — çizimlerin gerçek ekran olması
- Aynı oturum, 2026-12-24 16:24 — ortak bileşenler ve sıralı liste

---
tur: karar
durum: aktif
guncelleme: 2026-12-24
tags: [arayuz, mobil]
kaynak:
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# İki tema, sistem yazı tipi ve Lucide simgeleri

> Açık tema koyu yeşil ve beyaz, karanlık tema "Gece maçı"; kullanıcı seçer. Yazı tipi telefonunki, simgeler Lucide.

## Karar
Renk kodları, ölçüler ve ortak bileşenler [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 3. bölümünde; tema seçimi [FR-74](../../docs/02-functional-requirements.md)'te; simge paketi [mimaride](../../docs/03-technical-architecture.md). Tema seçimi telefonda saklanır, veritabanına yazılmaz.

## Bağlam
Agent yedi paleti tıklanınca değişen bir sayfada gösterdi. Kullanıcı ilk çizimin yeşilini açık, "Gece maçı"nı karanlık tema olarak seçti. Hangi temanın açılacağı sorulunca telefon ayarına uymak yerine kullanıcının da seçebilmesini istedi.

## Gerekçe
- Yeşil konuyu doğrudan anlatıyor; iki temanın yazıları okunurluk ölçüsünü geçti.
- Sistem yazı tipi onaylanan çizimlere en yakın görünüm, ek dosya gerektirmiyor.
- Lucide, çizimlerdeki ince çizgili simgelerle aynı tarzda.

## Vazgeçilen seçenekler
- **Yalnız telefon ayarına uymak:** Agent'ın önerisiydi; kullanıcı seçim de istedi.
- **Barlow, Rubik:** Dosya olarak eklenmesi gerekirdi.
- **Flutter'ın Material simgeleri:** Daha kalın, çizimlerden farklı.
- **Tasarım skill'leri** (frontend-design, mobile-ui-anti-slop, ui-ux-pro-max): İncelendi; kullanıcı skill eklemek istemedi. ui-ux-pro-max'in rezervasyon uygulamasına önerdiği mavi palet seçilen yeşille çakışıyordu.

## Sonuçlar
- Lucide'nin çizgisi çizimlerden biraz kalın (2'ye karşı 1,8); doküman Lucide'nin kendi kalınlığını yazar.
- Paketin sürümü kod aşamasında sabitlenecek.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-24-arayuz-parca-parca-cizimle]] — renklerin seçildiği çizim süreci
- [[2026-12-24-simge-tablosu-ve-yazim-bicimleri]] — simgelerin Lucide adları
- [[2026-12-24-dolu-simgeler-flutter-svg]] — Lucide'in çizemediği dolu simgeler
- [[2026-12-27-teslim-ve-uctan-uca-deneme]] — uygulama simgesi

## Kaynaklar
- Oturum `2fe311e0-54ae-48cc-8552-e1eefb569728`, 2026-12-24 14:36 — paletlerin istenmesi
- Aynı oturum, 2026-12-24 14:42 — iki temanın seçilmesi
- Aynı oturum, 2026-12-24 14:47 — "B olsun", kullanıcı da seçer
- Aynı oturum, 2026-12-24 15:06 ve 15:24 — skill'lerin incelenmesi ve "skill eklemeyelim"
- Aynı oturum, 2026-12-24 17:34 ve 17:37 — yazı tipi ve Lucide

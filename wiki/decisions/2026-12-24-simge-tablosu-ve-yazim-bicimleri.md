---
tur: karar
durum: aktif
guncelleme: 2026-12-24
tags: [arayuz, mobil]
kaynak:
  - wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Simgelerin Lucide karşılığı ve tarih, para, puanın yazılışı sabit

> Dokümandaki her simge adı tek tabloda bir Lucide simgesine bağlanır; tarih, saat, para, puan ve telefon her ekranda aynı biçimde yazılır.

## Karar
Tablolar [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 3. bölümünde ("Simgeler" ve "Yazım biçimleri"). Alt menü simgeleri 2. bölümde, bildirim türlerinin simgeleri Ekran 6'da.

- Ekran bölümleri simgeyi Türkçe adıyla verir (kalp, çatı …); tablo her adı bir Lucide adına bağlar (`heart`, `warehouse` …). Flutter'da `LucideIcons` sınıfı kullanılır.
- Tarih "20 Aralık", yıl farklıysa "20 Aralık 2025"; günlü tarih "Cmt 26 Aralık"; para "1.500 TL", kuruşluysa "1.250,50 TL"; puan "4,6"; telefon "+90 5XX XXX XX XX".
- Ortalamada dolu yıldız sayısı, gösterilen ortalamanın tam kısmıdır ("4,6" → 4).

## Bağlam
Kullanıcı kuralların 1. parçadaki gibi adım adım yazılıp yazılmadığını sordu ve tek hedefin "her bilgisayarda aynı şekilde çalışacak bir sistem" olduğunu vurguladı. Agent dokümanda yazmayan konular buldu: simgelerin yalnız Türkçe adı vardı, alt menü simgeleri ve tarih, para biçimleri hiç yazmıyordu. Kullanıcı "önerdiğin gibi yaz" dedi.

## Gerekçe
- Simgenin yalnız Türkçe adı yazılırsa başka bir bilgisayardaki yapay zekâ farklı bir simge seçebilir; yazılmayan biçimi de iki bilgisayar farklı yapabilir.

## Vazgeçilen seçenekler
Yok; kullanıcı öneriyi olduğu gibi kabul etti.

## Sonuçlar
- Adlar Lucide'in güncel listesinde ve `lucide_icons_flutter` 4.0.5'te (Lucide 1.81.0) tek tek doğrulandı.
- Agent iki simgeyi çizimdekinden farklı seçti ve bildirdi: sahip menüsündeki "Sahalar" düğmesine `land-plot` (çizimdeki saha simgesi Lucide'de yok); "başvuru sonuçlandı" bildirimine tik yerine mağaza (başvuru reddedilince tik yanlış olurdu).
- Lucide paketinin dolu simge çizemediği bu doğrulamada görüldü: [[2026-12-24-dolu-simgeler-flutter-svg]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-24-tema-yazi-tipi-ve-simgeler]] — Lucide'in seçildiği karar
- [[2026-12-24-dolu-simgeler-flutter-svg]] — dolu simgelerin çizimi
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]] — puanın yuvarlanması
- [[2026-12-25-oyuncu-ekranlari-kurallari]] — tabloya eklenen dört simge
- [[2026-12-27-rapor-ayrintilari]] — tarih aralığı ve sayı eki

## Kaynaklar
- Oturum `1fe9ef95-7618-4b21-bf71-33dcb2a0e007`, 2026-12-24 19:11 — "her bilgisayarda aynı şekilde çalışacak bir sistem"
- Aynı oturum, 2026-12-24 19:19 — belirsiz konuların ve önerilerin listesi
- Aynı oturum, 2026-12-24 19:27 — "evet önerdiğin gibi yaz"
- Aynı oturum, 2026-12-24 19:49 — doğrulama ve çizimden farklı iki simgenin bildirilmesi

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

# Dolu yıldız, kalp ve bayrak flutter_svg ile çizilir

> Lucide paketi içi dolu simge çizemediği için bu üç simge, Lucide'in kendi SVG çiziminden `flutter_svg` ile boyanarak çizilir.

## Karar
Kural [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) "Simgeler" bölümünde; paket ve `mobile/assets/icons/` klasörü [mimaride](../../docs/03-technical-architecture.md).

- Dosyalar lucide-static 1.81.0'daki `star.svg`, `heart.svg` ve `flag.svg`'dir; tek değişiklik `fill="currentColor"`.
- Renk `ColorFilter.mode(renk, BlendMode.srcIn)` ile verilir. Üç simgenin dolu olmayan hâli diğer simgeler gibi `LucideIcons`'tan gelir.

## Bağlam
Simge adları doğrulanırken `lucide_icons_flutter`'ın simgeleri yalnız çizgi olarak taşıyan bir yazı tipi olduğu, dolgu desteği olmadığı görüldü. Doküman ise puan yıldızlarını, favori kalbini ve şikâyet edilmiş bayrağı dolu istiyordu. Agent iki yol sundu; kullanıcı "flutter_svg olsun" dedi.

## Gerekçe
- Görünüm onaylanan çizimlerle aynı kalır.
- Çizimler 1.81.0'dan alınır: `lucide_icons_flutter` 4.0.5'in içindeki Lucide sürümü budur; yıldızın çizimi sonraki Lucide sürümlerinde değişti.

## Vazgeçilen seçenekler
- **Flutter'ın kendi dolu simgeleri:** Yeni paket gerektirmezdi ama çizgileri Lucide'den farklı görünür. Material simgeleri tema kararında da çizimlerden farklı olduğu için seçilmemişti.

## Sonuçlar
- Mobil paket listesine `flutter_svg` eklendi. Paket Flutter ekibinin paket deposundan gelir; dokümana yazılırken kontrol edildi.
- Paket sürümleri kod aşamasında sabitlenecek; dolu simgelerin Lucide sürümü o sürümle uyumlu olmalı.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-24-tema-yazi-tipi-ve-simgeler]] — Lucide'in seçilmesi ve sürümün kod aşamasında sabitlenmesi
- [[2026-12-24-simge-tablosu-ve-yazim-bicimleri]] — sorunun görüldüğü simge doğrulaması

## Kaynaklar
- Oturum `1fe9ef95-7618-4b21-bf71-33dcb2a0e007`, 2026-12-24 19:49 — dolgu desteğinin olmadığı ve A, B seçenekleri
- Aynı oturum, 2026-12-24 19:53 — "flutter_svg olsun"
- Aynı oturum, 2026-12-24 19:56 — lucide-static 1.81.0 çizimleri ve `flutter_svg`'nin deposu

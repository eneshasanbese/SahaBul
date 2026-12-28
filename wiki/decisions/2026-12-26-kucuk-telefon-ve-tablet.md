---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [arayuz, mobil]
kaynak:
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-4.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Küçük telefon ve tablet düzeni

> En küçük genişlik 320'dir; tablette telefon düzeni ortada, en çok 600 genişlikte durur.

## Karar
Kurallar [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 3. bölümünde, "Ekran boyutları" başlığında; [FR-65](../../docs/02-functional-requirements.md) oraya bağlanır.

- **Dar ekran veya büyütülmüş yazı:** Yan yana alanlar alt alta dizilir; sığmayan diğer yazılar alt satıra geçer.
- **Büyük yazı ayarı:** Yazılar en çok 1,3 kat büyür, alt menününki büyümez.
- **Tablet:** Aynı düzen, ortada en çok 600 genişlikte.
- **Yön:** Telefonda yalnız dikey, tablette ikisi de.
- **Raporlar'ın tarih alanı** kısa ay adıyla yazılır: "28 Kas – 24 Ara".

## Bağlam
FR-65 taşma olmamasını istiyordu, düzeni yazmıyordu. Agent riskli yazıları Roboto ile 320 ve 360 genişlikte ölçtü ve önerdi; kullanıcı hepsini kabul etti.

## Gerekçe
- Ölçümde normal yazı boyutunda taşma yalnız yan yana alanlarda çıktı: 320'de "Cmt 26 Aralık" sığmıyordu, "28 Kasım – 24 Aralık" 360'ta bile sığmıyordu.
- Android 16'yı hedefleyen uygulamalarda, kısa kenarı 600 ve üstü olan ekranda yön kilidi yok sayılır; tablette yatay kullanım bu yüzden çalışmalıdır.

## Vazgeçilen seçenekler
- **Tablette yan menü ve iki sütun:** Daha gösterişliydi, ama ekranların çoğuna ikinci bir düzen gerekirdi.

## Sonuçlar
Yazısını 1,3 kattan fazla büyüten kullanıcı bu sınırda kalır; agent bunu bildirdi, kullanıcı kabul etti.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-26-ikinci-parca-olcu-ayrintilari]] — ölçülerin dayandığı 360 genişlik
- [[2026-12-25-isletme-ekranlari-kurallari]] — tarih yazımı değişen Raporlar
- [[2026-12-27-telefon-bildirimi-ve-apk-ayrintilari]] — 600 sınırının listeli ekranlarda düzeltilmesi

## Kaynaklar
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-26 11:30 — ölçüm ve öneriler
- Aynı oturum, 2026-12-26 11:37 — önerilerin kabulü
- [Android 16 davranış değişiklikleri](https://developer.android.com/about/versions/16/behavior-changes-16), 2026-12-26'da bakıldı — yön kilidi

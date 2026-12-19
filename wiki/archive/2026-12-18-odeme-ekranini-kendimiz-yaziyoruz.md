---
tur: karar
durum: arsiv
guncelleme: 2026-12-19
tags: [odeme, mobil, backend]
kaynak:
  - wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.2026-12-18.jsonl
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Ödeme ekranını kendimiz yazıyoruz

> Kart formu iyzico'nun hazır sayfası değil, Flutter'da bizim yazdığımız ekrandır.

**Arşiv (2026-12-19):** Kart formunu bizim yazmamız sürüyor; iyzico'ya giden akış kalktı. Yerine geçen: [[2026-12-19-kendi-test-odeme-modulumuz]].

## Karar
Kart bilgisi kendi ekranımızda alınır. Flutter bilgiyi backend'e, backend iyzico'ya gönderir; sonuç aynı yoldan ekrana döner.

Kart kurallarını kullanıcı ayrı bir oturumda onayladı: kart alanlarının kontrolü, aynı kontrolün backend'de yinelenmesi, tutarı backend'in hesaplaması, çift ödemenin önlenmesi ve cevapsız ödemenin sorgulanması. Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), 6. bölüm.

## Bağlam
Agent, iyzico'nun sayfasını WebView ile açmayı önerdi. Kullanıcı ekranı kendilerinin yazmasını istedi.

## Gerekçe
- Kullanıcının tercihi. Ekranın tasarımı böylece tamamen projeye ait olur.
- Proje yalnız test kartıyla çalıştığı için bu yol makul görüldü.
- İstek backend'den gider, çünkü iyzico'nun gizli anahtarı mobil uygulamada korunamaz.

## Vazgeçilen seçenekler
- **iyzico'nun hazır sayfası (WebView):** Daha güvenlidir, çünkü kart bilgisi sisteme hiç girmez; ancak görünümü iyzico belirler.

## Sonuçlar
- Kart bilgisi backend'den geçer. Agent üç önlem önerdi, kullanıcı onayladı: veritabanına ve loglara yazılmaması, yalnız HTTPS ile gitmesi, ekranda test ortamı uyarısı bulunması.
- Canlı kullanıma geçilirse kart güvenliği (PCI DSS) yükümlülükleri ağırlaşır.
- 3D Secure sonraki sürüme bırakıldı.
- İstek akışı `docs/03-technical-architecture.md` yazılırken oraya da işlenmelidir.

## Bağlantılar
- [[2026-12-19-kendi-test-odeme-modulumuz]] — yerine geçen karar
- [[2026-12-18-uygulamadan-odeme-iyzico-sandbox]] — dayandığı karar
- [[2026-12-18-odeme-suresi-5-dakika]] — ödeme için ayrılan süre ve belirsiz ödeme

## Kaynaklar
- Oturum `aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de`, 2026-12-18 14:37 — kullanıcının kendi ekranını sorması ve seçeneklerin karşılaştırılması
- Aynı oturum, 14:42 — istek akışı
- Aynı oturum, 14:53 — kullanıcının açık onayı
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:08 — kart kurallarının onayı
- Aynı oturum, 22:52 — taslağın onayı (3D Secure'un ertelenmesi)

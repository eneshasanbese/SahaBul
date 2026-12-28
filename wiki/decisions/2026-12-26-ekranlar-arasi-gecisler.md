---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [arayuz, oturum]
kaynak:
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-4.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Ekranlar arası geçişler ve ilk ekran

> Oturum yoksa uygulama Giriş ile açılır; kayıt ve davet tamamlanınca yeniden giriş istenmez.

## Karar
Geçişlerin şeması [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 2. bölümünde, role göre dört parça.

- **Uygulama açılınca** oturum yoksa Giriş, varsa rolün ilk ekranı gelir.
- **Kayıt kodu doğrulanınca** oturum açılır ve rolün ilk ekranı gelir ([FR-04](../../docs/02-functional-requirements.md)). Saat seçerken kaydolan oyuncu aynı saha sayfasına döner.
- **Parola sıfırlanınca** Giriş açılır, "Parolan değişti. Yeni parolanla giriş yap." yazar.
- **Daveti hesabı olmayan veya pasif kişi kabul edince** oturum açılır, Takvim gelir (FR-67). Davet kabul edilemezse "Tamam" önceki ekrana döner.
- **Çıkış yapınca** Giriş açılır.
- **Yorum bildirimi** Saha yorumları'nı açar.

## Bağlam
Agent şemayı ekranların bölümlerinden çıkardı; bu altı geçiş hiçbir dokümanda yazmıyordu. Önerdi, kullanıcı ilk açılışı değiştirdi, kalanı kabul etti.

## Gerekçe
Kullanıcı gerekçe belirtmedi. Kod ve parola az önce girildiği için kayıt ve davetten sonra yeniden giriş istemeye gerek yoktur.

## Vazgeçilen seçenekler
- **Oturum yokken Sahalar'ın açılması:** Agent'ın önerisiydi; kullanıcı Giriş'i seçti. Sahalara girişsiz bakmak "Sahalara göz at" düğmesiyle sürer.

## Sonuçlar
- Oturumun açıldığı durumlar [mimariye](../../docs/03-technical-architecture.md) de yazıldı.
- Giriş yapmış oyuncu daveti kabul edince rolü değiştiği için oturumu kapanır; bu önceki kuraldır.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-24-yirmi-dort-ekran]] — şemadaki ekranlar
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]] — girişsiz gezinme ve kodla doğrulama
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — davetin kabul kuralları
- [[2026-12-19-veritabaninda-oturum-kaydi]] — açılan oturum
- [[2026-12-24-hesap-ekranlari-kurallari]] — kayıt ve parola sıfırlama ekranları
- [[2026-12-26-bildirim-metinleri]] — dokununca ekran açan bildirimler
- [[2026-12-26-davet-ekrani-iki-adim]] — davet ekranının adımları
- [[2026-12-27-davet-kabul-engelleri]] — girişten sonra davet ekranına dönüş

## Kaynaklar
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-26 11:30 — yazmayan altı geçiş ve öneriler
- Aynı oturum, 2026-12-26 11:37 — ilk açılışta Giriş, diğer öneriler kabul

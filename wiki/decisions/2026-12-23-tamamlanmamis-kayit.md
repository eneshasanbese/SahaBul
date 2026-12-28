---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [hesap, oturum]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
tarih: 2026-12-23
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# E-posta doğrulanmadan kayıt tamamlanmış sayılmaz

> Kodu girmeyen kişi kayıtlı değildir: parola sıfırlayamaz, aynı e-postayla baştan kaydolur.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-01, FR-04 ve FR-05; hesap durumları [yetkilendirme dokümanı](../../docs/06-authentication-authorization.md), 2. bölüm.

- Yeniden kayıtta ad, telefon, parola ve rol eskilerinin yerine geçer.
- Kayıt ekranı e-postanın kayıtlı olduğunu söyler; giriş ve parola sıfırlama ekranları söylemez.

## Bağlam
Telefon benzersiz olunca bir çıkmaz doğdu: kişi kodu girmeden numarasını başkası doğrularsa ne kaydını bitirebiliyor ne de numarasını değiştirebiliyordu. Agent bunu gösterdi, yeniden kaydolma kuralını kullanıcı onayladı.

Agent sonra "doğrulanmamış hesap" parolasını sıfırlarsa ne olacağını sordu. Kullanıcı, e-postasını doğrulamayanın zaten kaydolmuş sayılmaması gerektiğini söyledi; cevap bundan çıktı. Veritabanındaki satır yarım kalmış kayıttır, hesap değildir.

## Gerekçe
- Hesap tek yoldan, kayıt koduyla doğrulanır.
- Kayıt ekranındaki açık hata kullanıcının bilinçli tercihidir.

## Vazgeçilen seçenekler
- **Parola sıfırlamanın hesabı da doğrulaması:** Numara için ayrıca kontrol gerekirdi.
- **Kod girilirken alınmış numara için ayrı hata kodu:** Kullanıcı önce istedi, sonra kaldırdı; kayıttaki telefon hatası kullanılır.
- **Yeniden kayıtta ilk rolün kalması:** Form baştan doldurulduğu için son seçim geçerlidir.

## Sonuçlar
- Başkası aynı e-postayla yeniden kaydolursa, kod ekranındaki gerçek sahip hesabı onun parolasıyla doğrulayabilir; parolasını sıfırlayarak geri alır. Agent bu küçük riski bildirdi ve önlem önermedi, kullanıcı itiraz etmedi. **2026-12-26:** Kod artık parolayla birlikte doğrulanıyor, risk kapandı: [[2026-12-26-hesap-ve-oturum-ayrintilari]].
- Parola sıfırlamada e-posta gönderilemezse hata gösterilmez, loga yazılır; yoksa e-postanın kayıtlı olduğu anlaşılırdı.

## Bağlantılar
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]] — kodla doğrulama kararı
- [[2026-12-20-telefon-ve-vergi-numarasi-benzersiz]] — çıkmazı doğuran kural
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — pasif hesabın ayrı kuralı
- [[2026-12-19-e-posta-brevo]] — kodları gönderen servis
- [[2026-12-24-hesap-ekranlari-kurallari]] — parola sıfırlamanın üç adımlı ekranı
- [[2026-12-26-hesap-ve-oturum-ayrintilari]] — kodun parolayla birlikte doğrulanması
- [[2026-12-26-giris-engeli-yazilari]] — kaydı tamamlanmamış kişinin girişte gördüğü yazı

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:53 — çıkmazın gösterilmesi
- Aynı oturum, 2026-12-23 18:07 — yeniden kayıt ve hata mesajları
- Aynı oturum, 2026-12-23 18:09 — küçük riskin bildirilmesi
- Aynı oturum, 2026-12-23 19:15 — rol ve hata kodu
- Aynı oturum, 2026-12-23 20:03 ve 20:07 — parola sıfırlama
- Aynı oturum, 2026-12-23 20:34 — gönderim hatasının gizlenmesi
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 14:06 — riskin kapanması

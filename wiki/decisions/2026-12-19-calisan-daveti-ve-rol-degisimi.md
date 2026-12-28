---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [yetki, oturum]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Davet kontenjanlıdır, davet edilen oyuncunun rolü değişir

> Sahip aradığı kişi sayısını belirtip birden çok kişiyi davet eder; ilk kabul edenler çalışan olur, oyuncu hesabı çıkarılınca oyuncuya döner.

## Karar
- Davet birden çok kişiye gönderilir; aranan sayı dolana kadar ilk kabul edenler alınır.
- Oyuncu hesabı olan kişi daveti kabul edince aynı hesabın rolü çalışan olur, işletmeden çıkarılınca yeniden oyuncu olur.
- Davetle açılmış hesap, işletmeden çıkarılınca pasif olur. Yeni davetle veya aynı e-postayla yeniden kaydolarak açılır.
- Davet 7 gün geçerlidir.

Kuralların güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-01, FR-13, FR-14, FR-66 ve FR-67; rol değişimi ve hesap durumları [yetkilendirme dokümanı](../../docs/06-authentication-authorization.md), 1. ve 2. bölüm.

## Bağlam
Önceki karar ([[2026-12-18-calisan-daveti]]) çıkarılan çalışanın hesabını ve oyuncu hesabı olan birinin davet edilmesini açık bırakmıştı; oyuncu olmak isteyen çalışana ikinci hesap öneriyordu. Rol değişimini ve kontenjanı kullanıcı kendisi önerdi.

Pasif hesabın yeniden kaydolup oyuncu olabilmesi ilk taslakta yoktu. Kullanıcı bunu ekletti; "işletme sahibi" seçilirse ne olacağı ayrıca soruldu ve aynı kural kabul edildi.

## Gerekçe
- Parolayı sahip hiç bilmez, işlemi kimin yaptığı net kalır.
- Hesabın yine aynı anda tek rolü vardır; yalnız rol değişir.
- Rolün ancak davet kabul edilince değişmesi, sahibin e-postasını bildiği birini çalışana çevirmesini önler.
- Çalışan saha kiralayamadığı için gelecek rezervasyonu veya ilanı olan oyuncu önce bunları bitirir; kayıtlar sahipsiz kalmaz. Rezervasyon en çok 14 gün ilerisine yapıldığından bekleme sınırlıdır.
- Kayıt kodunun 10 dakikalık süresi, e-postayı geç gören kişiye yetmezdi.

## Vazgeçilen seçenekler
- **Hesabı sahibin geçici parolayla açması:** Parolayı bir süre iki kişi bilirdi.
- **Davetle açılmış hesabı kalıcı kapatmak:** Kişi başka işletmede çalışmak için yeni e-posta kullanmak zorunda kalırdı.
- **Pasif hesaba giriş izni:** İşletmesiz çalışan için ek ekran ve durum gerekirdi.
- **Davet kabulünde rezervasyonları otomatik iptal etmek:** Kural 5'e istisna isterdi, ilana katılanlar maçsız kalırdı.
- **Rezervasyonları çalışanken de geçerli tutmak:** Çalışan arayüzüne oyuncu ekranları eklenirdi.
- **24 saatlik davet:** E-postayı ertesi gün gören daveti kaçırırdı.
- **Davet 7 gün, kod 10 dakika:** Kişi başına ikinci e-posta ve fazladan adım gerektirirdi.

## Sonuçlar
- Sahip rolüyle açılan eski pasif hesap bir daha çalışan olamaz, çünkü sahip davet kabul edemez.
- Son yer için aynı anda gelen isteklerden backend'in ilk işlediği kabul edilir.
- Eski kayıtlarda kişinin o günkü adı kalır; veri modeli adı işlem kaydıyla birlikte saklamalıdır.
- Doğrulanmamış hesabın davette yok sayılması, rol değişince oturumun kapanması ve çalışanın telefonunu girmesi agent önerisidir; kullanıcı açıkça onayladı.
- Davet kişi bazında iptal edilir; diğerlerinin daveti sürer ve aranan sayı değişmez. Kişi bazını kullanıcı seçti, sayının değişmemesini agent yazıp bildirdi ve kullanıcı itiraz etmedi.
- Pasif hesap daveti kabul ederken yalnız yeni parola belirler, telefonu değişmez. Agent önerdi, kullanıcı onayladı.

## Bağlantılar
- [[2026-12-18-calisan-daveti]] — yerine geçtiği karar (arşiv)
- [[2026-12-18-roller-ve-isletme-onayi]] — çalışan rolünün gerekçesi
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]] — kullanılan kod yöntemi
- [[2026-12-19-veritabaninda-oturum-kaydi]] — çıkarılan çalışanın erişiminin hemen kesilmesi
- [[2026-12-19-e-posta-brevo]] — davet kodlarını gönderen servis
- [[2026-12-19-telefon-bicimi]] — davet kabulünde girilen telefon
- [[2026-12-23-tamamlanmamis-kayit]] — kaydını tamamlamamış kişi
- [[2026-12-20-sikayet-nedeni-ve-sonucu]] — şikâyet kaydındaki ad
- [[2026-12-26-ekranlar-arasi-gecisler]] — davet kabul edilince açılan ekran
- [[2026-12-26-davet-ekrani-iki-adim]] — davet ekranının adımları
- [[2026-12-27-davet-kabul-engelleri]] — kabul edemeyen kişinin gördüğü yazılar
- [[2026-12-27-kodu-gitmeyen-davetli]] — e-postası gönderilemeyen kişi
- [[2026-12-27-davet-ve-calisan-ayrintilari]] — 10 kişi sınırı, engeller ve bildirimler

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 12:27 — rol değişimi ve pasif hesap
- Aynı oturum, 12:38 — kontenjan ve önce gelecekteki kayıtların bitmesi
- Aynı oturum, 12:40 — 7 günlük süre
- Aynı oturum, 13:33 ve 13:34 — pasif hesabın yeniden kaydolması, son yer kuralı
- Aynı oturum, 13:50 — taslağın ve agent önerilerinin onayı
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:51 — önceki karardan süren gerekçe ve geçici parola seçeneği
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-23 19:59 — kişi bazında iptal ve pasif hesabın kabulü

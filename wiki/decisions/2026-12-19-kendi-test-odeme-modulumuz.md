---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [odeme, backend, mobil]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# iyzico yerine kendi test ödeme modülümüz

> Ödemeyi backend'deki kendi modülümüz canlandırır; iyzico kullanılmaz, kart formunu yine biz yazarız.

## Karar
- Ödeme, backend'deki test ödeme modülüyle yapılır. Yalnız tanımlı test kartları kabul edilir.
- Kart formu Flutter'da bizim yazdığımız ekran olarak kalır; alan kontrolleri değişmez.
- İade, iptalle aynı anda kaydedilir.

Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), 6. ve 7. bölüm; [teknik mimari](../../docs/03-technical-architecture.md), 8. bölüm.

## Bağlam
Agent, mimari yazılmadan iyzico anahtarlarının denenmesini önerdi. Kullanıcı bu işlemlerin iyzico'ya bağlı olmadan yapılıp yapılamayacağını sordu. Kısa süre önce dış servislerin çokluğuna da itiraz etmişti.

## Gerekçe
- iyzico'nun test ortamında da gerçek para çekilmeyecekti.
- `proje.md` ödeme istemiyor; uygulamanın yalnız mock veya statik veriyle çalışmamasını ve gerçek bir backend'e bağlanmasını istiyor. Agent'ın yorumuna göre kayıtlar yayındaki veritabanında oluştuğu için şart karşılanır; bu yorum dersin hocasına sorulmadı.
- Bir dış servis, anahtar denemesi ve cevapsız ödeme yönetimi kalkar.

## Vazgeçilen seçenekler
- **iyzico test ortamı:** Gerçek bir ödeme servisiyle entegrasyon olurdu, ama dış servis ve ek hata durumları getirirdi.

## Sonuçlar
- Sunumda gerçek bir ödeme servisine bağlanıldığı söylenemez.
- Gerçek kart girilse de reddedilir. Kart bilgisi veritabanına ve loglara yazılmaz.
- FR-28, FR-37, FR-38, FR-44 ve proje tanımının 5. bölümü değişti; sonradan FR-58'deki "iadenin sonucu" da "yapılan iade" oldu.

## Bağlantılar
- [[2026-12-18-uygulamadan-odeme-iyzico-sandbox]] — yerine geçtiği karar (arşiv)
- [[2026-12-18-odeme-ekranini-kendimiz-yaziyoruz]] — iyzico akışı düşen, kart formu kısmı süren karar (arşiv)
- [[2026-12-19-odeme-suresi-ek-sure-kalkti]] — ödeme süresine etkisi
- [[2026-12-19-fotograflar-veritabaninda]] — dış servisi azaltan diğer karar
- [[2026-12-18-iptal-siniri-3-saat]] — iade kuralı
- [[2026-12-18-takvim-ve-aninda-rezervasyon]] — ödemeyle kesinleşen rezervasyon
- [[2026-12-23-suresi-dolan-ayirma-silinmez]] — reddedilmiş denemelerin kalması
- [[2026-12-25-oyuncu-ekranlari-kurallari]] — test kartlarının ödeme ekranında gösterilmesi

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-19 10:43 — kullanıcının sorusu ve iki seçenek
- Aynı oturum, 10:45 — kullanıcının seçimi ve doküman değişikliklerinin onayı

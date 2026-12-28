---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [odeme, rezervasyon]
kaynak:
  - wiki/raw/sessions/527dc4e5-6792-4ec0-8398-e9c120975cb4.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-25.jsonl
tarih: 2026-12-25
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Oyuncu ödemeden çıkınca ayrılan saat hemen boşalır

> Çıkışta onay sorulur ve saat bırakılır; ödemesi bekleyen saati varken başka saat seçen oyuncunun eski saati sorulmadan bırakılır.

## Karar
- Oyuncu ödeme ekranından çıkmak isterse onay sorulur. Onaylarsa saat 5 dakika dolmadan boşalır.
- Ödemesi bekleyen saati varken başka saat seçerse eskisi boşalır, yenisi ayrılır; ayrıca onay sorulmaz.
- Yeni seçtiği saat o anda dolmuşsa eskisi yine boşalır; oyuncunun ayrılmış saati kalmaz.

Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-28; pencere ve yazılar [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md), Ekran 10.

## Bağlam
İki soru 2. parçadan beri [[acik-kararlar]] sayfasındaydı. Agent 3. parçayı çizerken ikisini de seçenekleriyle sordu. Kararlar dokümana yazılmış olarak geldi; kullanıcı 2026-12-25'te kendisinin verdiğini doğruladı. Yeni saatin dolmuş olması durumunu agent wiki'ye işlerken fark edip sordu; kuralı kullanıcı koydu.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi. Agent'ın önerirken yazdıkları:
- Saati hemen bırakmak daha basittir; diğer seçenek listeye yeni bir kart gerektirir.
- Çıkınca saat bırakıldığı için ödemesi bekleyen ikinci saat yalnız uygulama kapanınca ortaya çıkar.

## Vazgeçilen seçenekler
- **Saati süre dolana kadar tutmak:** Oyuncu Rezervasyonlarım'daki "Ödeme bekliyor" kartından geri dönecekti.
- **Yeni seçimi engellemek:** "Ödemesi bekleyen bir saatin var" yazıp o saate döndürecekti.
- **Yeni saat dolmuşsa eskisini korumak:** Agent, oyuncu iki saati birden kaybetmesin diye önerdi; kullanıcı eskisinin boşalmasını istedi.

## Sonuçlar
- Bırakılan ayırma da `EXPIRED` olur; [veritabanı tasarımı](../../docs/04-database-design.md) ve [yetki tablosu](../../docs/06-authentication-authorization.md) buna göre güncellendi.
- Yeni saat dolma dışında bir nedenle ayrılamazsa da (ör. saha yayından kalktıysa) eskisi boşalır. Agent genişletti, kullanıcı 2026-12-27'de onayladı.
- Ödemenin sonucu öğrenilene kadar ekrandan çıkılamaz (FR-38), bu yüzden bırakma ile ödeme aynı anda olmaz.
- Eski ayırma ayrı bir transaction'da bırakılır; yoksa yeni saat alınamayınca eskisi de geri gelirdi. Bunu agent [mimariye](../../docs/03-technical-architecture.md) ekledi.

## Bağlantılar
- [[acik-kararlar]] — bu kararla kapanan sorular
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-19-odeme-suresi-ek-sure-kalkti]] — 5 dakikalık süre
- [[2026-12-23-suresi-dolan-ayirma-silinmez]] — bırakılan ayırmanın da kayıtta kalması
- [[2026-12-25-oyuncu-ekranlari-kurallari]] — aynı parçada çıkan diğer kurallar
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — kuralın genişletilmesi

## Kaynaklar
- Oturum `527dc4e5-6792-4ec0-8398-e9c120975cb4`, 2026-12-24 21:46 ve 21:49 — seçenekler ve öneri
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-25 20:34 — kararların listelenmesi
- Aynı oturum, 2026-12-25 20:37 — "o kararları ben verdim"
- Aynı oturum, 2026-12-25 21:22 ve 21:28 — dolmuş saat sorusu ve "eskisinin boşalmasını istiyorum"

---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [arayuz, mobil]
kaynak:
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-3.jsonl
  - wiki/raw/sessions/304b6e46-e05c-483e-a907-a3c35284278e.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# 2. parçanın eksik ölçüleri

> Ölçüler 360 genişliğe göredir, seçim penceresi önceki pencerenin üstünde açılır; kalan sekiz ayrıntı çizimdeki değerlerle yazıldı.

## Karar
On ayrıntı [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 3. bölümünde, ilgili bileşenin satırında:

- **Telefon genişliği:** Ölçüler 360 dp genişliğe göredir, bileşenler ekranın genişliğine uyar.
- **Seçim penceresi** Filtrele gibi bir pencereden açılırsa onun üstünde açılır; kapanınca oraya dönülür, seçilenler kaybolmaz.
- **Ölçü ve hiza:** seçim alanının oku, alt menü ve rozet, şikâyet bayrağı, "İşletme" etiketi, penceredeki hata yazısı, puan özetinin uzun başlığı, iki satırlık adres, "Eşleşen il yok." satırı.

## Bağlam
2. parça yalnız dokümandan yeniden çizilince (47 telefon) agent on ayrıntının yazmadığını gördü. Kullanıcı önerileri isterken 2. parçanın çok karmaşık olup olmadığını, gerekirse baştan yapabileceğini de sordu. Agent baştan yapmamayı önerdi; kullanıcı önerileri kabul etti.

## Gerekçe
- Değerler o çizimden alındı; yeni bir görünüm gelmedi.
- Kişi seçimden sonra Filtrele'ye dönüp devam eder; seçim penceresi bu yüzden onun yerine değil, üstünde açılır.

## Vazgeçilen seçenekler
- **2. parçayı baştan yazmak:** Ekran başına sözcük sayısı 3., 4. ve 5. parçadan azdı, dokümandan yapılan çizim yalnız küçük eksikler buldu. Sonraki parçalar da aynı bileşenleri kullandığı için hepsi yeniden kontrol edilirdi.
- **Seçim penceresinin öncekinin yerine açılması:** Yönetici ekranlarındaki karar penceresi böyledir, ama orada önceki pencereye dönülmez.

## Sonuçlar
2. parçada açık ayrıntı kalmadı. Küçük telefon ve tablet düzeni ayrıca kararlaştırılacak; 360 genişlik yalnız ölçülerin dayanağıdır.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan on ayrıntı
- [[2026-12-24-baglanti-hatasi-ve-secim-pencereleri]] — seçim penceresinin önceki kararı
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — 2. parçanın kuralları
- [[2026-12-26-kucuk-telefon-ve-tablet]] — daha dar ve daha geniş ekranların düzeni

## Kaynaklar
- Oturum `304b6e46-e05c-483e-a907-a3c35284278e`, 2026-12-24 21:21 — dokümanda yazmayan on ayrıntı
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-26 11:18 — on öneri ve 2. parçanın değerlendirilmesi
- Aynı oturum, 2026-12-26 11:25 — "önerilerini kabul ediyorum, dokümana yazıp wiki'ye işle"

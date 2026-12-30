---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [yorum, ilan, bildirim]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27-2.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Değerlendirme ve oyuncu ilanı ayrıntıları

> Kapanan ilanın yerine yenisi açılabilir; ilan önceden kapanmış olsa da iptal edilen maç kabul edilmiş oyunculara bildirilir.

## Karar
Kurallar [FR-47, FR-48, FR-58 ve FR-72](../../docs/02-functional-requirements.md)'de; ayrıntı [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 9 ve 12–15'te, [yetki dokümanında](../../docs/06-authentication-authorization.md) ve 24–29 numaralı prompt'lardadır.

**Değerlendirme (24, 25)**
- Aynı cevap art arda iki kez gönderilirse tek cevap yazılır.
- Saha yayından kalkmış veya sahibi askıda olsa da oynanan maç değerlendirilir. O sahanın yorumlarına oyuncu cevap yazamaz; saha yalnız yayından kalkmışsa sahibi yazabilir.
- Cevap yazılırken yorum kaldırıldıysa pencere kapanır ve nedeni yazar. Gönderirken hata olur ve pencere kapatılırsa ekran yenilenir.
- Saha yayından kalktıysa oyuncu yorumların yerinde "Saha şu an yayında değil" görür.

**İlan (26, 28)**
- Kapanan ilanın yerine süre varsa yenisi açılabilir.
- Saha yayından kalkarsa veya sahibi askıya alınırsa ilan listede kalır.
- Mevki ve seviye filtresi aynı satırda aranır.
- Kapanan ilanlar maç tarihine göre yeniden eskiye sıralanır. Bekleyen istek sayısını yalnız ilan sahibi görür.
- Yarım formdan çıkarken onay sorulur. İlan artık açılamıyorsa ekran kapanır ve nedeni yazar. Bağlantı koptuysa açılmış ilan gösterilir, ikincisi oluşmaz.

**Katılma isteği (27, 29)**
- İlan önceden kapanmışken rezervasyon iptal edilirse kabul edilmiş oyuncular yine "Maç iptal edildi" bildirimi alır.
- İlan kapandıktan sonra sahibi oyuncu çıkaramaz, oyuncu vazgeçebilir. Dolmuş ilandan oyuncu çıkarılabilir.
- Son 1 saatte vazgeçme ve çıkarma kapanır; istek, geri çekme, kabul ve ret maça 30 dakika kalana kadar sürer.
- "İsteklerim"de oynanmış ve iptal edilmiş maçlar altta durur. Geri çekilen istek için bildirim gitmez.
- Süren ve biten maç, dolan son yer, cevap beklemeyen istek ve çıkarılamayan oyuncu için yazılar eklendi. Karşı taraf isteği değiştirdiyse pencere yazısız kapanır. Bir isteğe cevap verilirken diğerlerinin düğmelerine basılamaz.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde bunların onaylanmış sayılacağı söylenince "evet, hepsini onaylıyorum" dedi.

## Gerekçe
- Cevap silinemediği için bağlantı kopunca çoğalmamalıdır.
- Rezervasyon geçerli kaldığı için ilan da listede kalır.
- Bildirim gitmeseydi oyuncu iptal edilen maça gidebilirdi.
- Eski maçlar "İsteklerim"in başında kalmasın diye alta alındı.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Emoji telefonda 1, backend'de en az 2 karakter sayılıyordu; sayaç backend gibi saydırıldı. Bütün uzun yazı alanlarını etkiler (05).

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-18-yorum-kurallari]] — yorum ve cevap hakkı
- [[2026-12-18-oyuncu-ilani-kurallari]] — ilanın temel kuralları
- [[2026-12-23-ilan-kapaninca-bildirim]] — genişletilen bildirim kuralı
- [[2026-12-20-kabul-edilen-oyuncuyu-cikarma]] — çıkarmanın sınırı
- [[2026-12-19-askiya-almanin-etkileri]] — askıdaki işletmenin ilanları
- [[2026-12-25-oyuncu-ekranlari-kurallari]] — ilan ekranlarının önceki kuralları
- [[2026-12-27-suren-mac-yazisi]] — rezervasyondaki benzer yazı
- [[2026-12-27-kullanici-ve-sikayet-ayrintilari]] — ilanı kaldırılan oyuncunun yeni ilanı
- [[2026-12-30-ilan-sahibi-numaraya-dokunarak-arar]] — ilan sahibinin oyuncuyu araması
- [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]] — kod yazılırken netleşen ayrıntılar

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-27 11:57 ve 12:17 — değerlendirme
- Aynı oturum, 2026-12-27 12:45 ve 13:59 — ilan
- Aynı oturum, 2026-12-27 13:16 ve 14:14 — katılma isteği
- Aynı oturum, 2026-12-27 16:25 — toplu onay

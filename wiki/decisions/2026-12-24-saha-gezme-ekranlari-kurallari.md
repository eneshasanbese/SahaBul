---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [arayuz, saha]
kaynak:
  - wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Saha gezme ekranlarının kuralları

> Girişsiz kişinin alt menüsünde Sahalar ve Giriş yap var; saat ayırmak isteyince giriş penceresi açılır. Yayından kalkan saha favorilerde soluk kalır; sahalar puana göre sıralanır.

## Karar
Ayrıntı [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md): alt menü 2., ekranlar 6. bölümde. Kurallar [FR-22, FR-24 ve FR-62](../../docs/02-functional-requirements.md)'de, şikâyet sınırı [yetki tablosunda](../../docs/06-authentication-authorization.md).

- **Girişsiz alt menü:** Sahalar ve Giriş yap; yalnız Saha arama'da görünür.
- **Girişsiz kişi** kalp, cevap ve şikâyet düğmelerini görmez. Saat seçip "Saati ayır"a basınca alttan giriş penceresi açılır; girişten sonra aynı sayfaya, seçtiği saatle döner.
- **Saha kartı:** İşletme adı ve altında saha adı yazar; ad araması ikisinde de yapılır.
- **Fiyat filtresi:** Tarih ve saat seçildiyse o saatin fiyatına, seçilmediyse sahanın en düşük fiyatına bakar.
- **Yayından kalkan saha** favorilerde soluk görünür, "Şu an yayında değil" yazar ve açılmaz.
- **Sıra:** Saha arama'da ortalama puanı yüksek olan üstte, puanı olmayanlar sonda; Favorilerim'de son eklenen üstte.
- **Şikâyet:** Kimse kendi yazdığını şikâyet edemez; sahip ve çalışan, işletme adına yazılmış cevabı şikâyet edemez.
- **Puan yıldızı** için temalara yeni renk eklendi.

## Bağlam
Agent 2. parçayı çizip altı öneriyle sundu; girişsiz kişinin alt menüsü ve görünmeyen favori için ikişer seçenek vardı. Kullanıcı alt menülü seçeneği istedi, diğer önerileri kabul etti ve giriş penceresini ayrıca beğendiğini söyledi. Sıralama dokümanda yoktu; agent önerdi, kullanıcı "öyle kalsın" dedi.

## Gerekçe
- Bir işletmenin birden çok sahası olduğu için kartta yalnız saha adı yetmez.
- Ayrıntı ekranlarında alt menü olmaması, arayüz dokümanındaki alt menü kuralından gelir. Saha sayfasında ekranın altını saat seçilince çıkan seçim çubuğu kullanır; alt menüyle üst üste binerdi.

## Vazgeçilen seçenekler
- **Girişsiz kişiye alt menü vermemek:** Geri tuşu Giriş ekranına dönecekti.
- **Yayından kalkan sahayı favorilerde hiç göstermemek.**

## Sonuçlar
- Agent çizimde olmayan birkaç ayrıntı ekledi ve bildirdi: filtre hataları ("Tarih ve saati birlikte seç." ve fiyat aralığı hatası), "Bugün için saat kalmadı" yazısı, cevap ve şikâyet pencerelerinin hataları, akşam fiyatı notunun "Akşam fiyatı başlangıcı: 18:00" biçimi.
- Kendi içeriğini şikâyet etme sınırı, backend'i yazan kişi de görsün diye yetki tablosuna da yazıldı.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan iki soru
- [[2026-12-24-arayuz-parca-parca-cizimle]] — kuralların çıktığı çizim ve onay süreci
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]] — sıralamanın eşitlik kuralları
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]] — girişsiz gezinmenin önceki kararı
- [[2026-12-19-saha-ve-sikayet-yetkileri]] — şikâyet yetkisinin önceki kararı
- [[2026-12-26-ikinci-parca-olcu-ayrintilari]] — 2. parçanın eksik ölçüleri
- [[2026-12-26-prompt-sirasi]] — ekranların ayrı prompt'lara bölünmesi
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — filtre, saat seçimi ve görünmeyen saha

## Kaynaklar
- Oturum `1fe9ef95-7618-4b21-bf71-33dcb2a0e007`, 2026-12-24 18:03 — altı öneri ve iki seçenek
- Aynı oturum, 2026-12-24 18:49 — "Girişsiz alt menülü olsun … Diğer bahsettiğin önerileri de kabul ediyorum"
- Aynı oturum, 2026-12-24 18:50 — ayrıntı ekranlarında alt menü olmamasının nedeni
- Aynı oturum, 2026-12-24 19:00 — çizimsiz ayrıntılar ve sıralama önerisi
- Aynı oturum, 2026-12-24 19:04 — "evet öyle kalsın"

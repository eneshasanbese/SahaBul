# SahaBul Wiki — İşlem Kaydı

Yalnız sona eklenir; eski kayıtlar düzenlenmez.

## [2026-12-18] setup | Wiki kuruldu
- Klasörler, kurallar (`wiki/AGENTS.md`) ve `wiki-ingest`, `wiki-query`, `wiki-lint` skill'leri eklendi.
- Henüz işlenmiş oturum yok.

## [2026-12-18] ingest | proje tanımı oturumu
- Kaynak: `wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.2026-12-18.jsonl` (oturum sürerken alınan ilk kopya: `wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.jsonl`)
- Yeni: `wiki/sources/sessions/2026-12-18-proje-tanimi-oturumu.md`, `wiki/topics/acik-kararlar.md` ve `wiki/decisions/` altında 7 karar sayfası
- Güncellenen: `wiki/index.md`

## [2026-12-18] ingest | backend seçimi oturumu
- Kaynak: `wiki/raw/sessions/82dd18bb-fd17-41d9-86d4-6a47d1dc719f.jsonl`; PostgreSQL ve Flyway onayı için `wiki/raw/sessions/634e184b-973e-4792-ab53-1b578a13c7fb.jsonl` (ingest oturumu, sürerken alınan kopya)
- Yeni: `wiki/sources/sessions/2026-12-18-backend-secimi-oturumu.md`, `wiki/decisions/2026-12-18-backend-spring-boot.md`, `wiki/decisions/2026-12-18-postgresql-ve-flyway.md`
- Güncellenen: `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-18] ingest | işlevsel gereksinimler oturumu
- Kaynak: `wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl` (oturum sürerken alınan kopya)
- Yeni: `wiki/sources/sessions/2026-12-18-islevsel-gereksinimler-oturumu.md` ve `wiki/decisions/` altında 12 karar sayfası
- Güncellenen: ödeme ekranı, iyzico ve yorum kararları; bağlantı için takvim, iptal, roller, kapsam ve backend kararları; `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-19] ingest | mimari dokümanı oturumu
- Kaynak: `wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl` ve devamı için `wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.2026-12-19.jsonl` (oturum sürerken alınan kopyalar)
- Yeni: `wiki/sources/sessions/2026-12-19-mimari-dokumani-oturumu.md` ve `wiki/decisions/` altında 9 karar sayfası
- Arşivlenen: iyzico test ortamı, ödeme ekranı ve ödeme süresi kararları (`wiki/archive/`)
- Güncellenen: iptal, takvim, backend, PostgreSQL, girişsiz gezinme, çalışan daveti ve Firebase kararları; `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-19] ingest | yetkilendirme dokümanı oturumu
- Kaynak: `wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl` (oturum sürerken alınan kopya)
- Yeni: `wiki/sources/sessions/2026-12-19-yetkilendirme-dokumani-oturumu.md` ve `wiki/decisions/` altında 7 karar sayfası
- Arşivlenen: çalışan daveti kararı (`wiki/archive/2026-12-18-calisan-daveti.md`)
- Güncellenen: roller, yorum, vergi numarası, iptal, oyuncu ilanı, girişsiz gezinme, oturum kaydı ve Brevo kararları; mimari oturumu özeti; `wiki/index.md`

## [2026-12-23] ingest | veri modeli oturumu
- Kaynak: `wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl` (oturum sürerken alınan kopya)
- Yeni: `wiki/sources/sessions/2026-12-23-veri-modeli-oturumu.md`, `wiki/lessons/dokuman-tutarlilik-kontrolu.md` ve `wiki/decisions/` altında 8 karar sayfası
- Güncellenen: çalışan daveti, tek yönetici, yorum, 14 gün sınırı, son dakika ve Firebase kararları; bağlantı için oyuncu ilanı, telefon biçimi, vergi numarası, şikâyet yetkileri, girişsiz gezinme, PostgreSQL, dört fiyat, dolu saat, askıya alma, Brevo, ödeme süresi ve test ödeme kararları; `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-24] ingest | arayüz tasarımı oturumu
- Kaynak: `wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl` (oturum sürerken alınan kopya)
- Yeni: `wiki/sources/sessions/2026-12-24-arayuz-tasarimi-oturumu.md`, `wiki/topics/arayuz.md`, `wiki/lessons/kisa-ve-konuda-cevap.md` ve `wiki/decisions/` altında 5 karar sayfası
- Güncellenen: tamamlanmamış kayıt, telefon ve vergi numarası, kapsam kararları (bağlantı); `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-24] ingest | saha gezme ekranları oturumu
- Kaynak: `wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl` (oturum sürerken alınan kopya)
- Yeni: `wiki/sources/sessions/2026-12-24-saha-gezme-ekranlari-oturumu.md`, `wiki/lessons/uzun-iste-kapsam-onceden-soylenir.md` ve `wiki/decisions/` altında 5 karar sayfası
- Güncellenen: tema, parça parça çizim, girişsiz gezinme, şikâyet yetkileri ve il-ilçe kararları ile `wiki/lessons/kisa-ve-konuda-cevap.md` (bağlantı); `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-25] ingest | oyuncu ekranları oturumu
- Kaynak: `wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.jsonl` (oturum sürerken alınan kopya); çizimler için `wiki/raw/sessions/02d2bc1d-9ccb-410b-9395-f60a3fcb3d4e.jsonl` ve `wiki/raw/sessions/527dc4e5-6792-4ec0-8398-e9c120975cb4.jsonl`; yalnız açık ayrıntılar için `wiki/raw/sessions/304b6e46-e05c-483e-a907-a3c35284278e.jsonl`
- Yeni: `wiki/sources/sessions/2026-12-25-oyuncu-ekranlari-oturumu.md`, `wiki/decisions/2026-12-25-odemeden-cikinca-saat-bosalir.md`, `wiki/decisions/2026-12-25-oyuncu-ekranlari-kurallari.md`, `wiki/lessons/cizimde-yeni-icerik-az-tutulur.md`, `wiki/lessons/uygulamada-yazilan-dokuman-depoya-alinir.md`
- Güncellenen: oyuncu ilanı, test ödeme, askıya alma, simge tablosu, parça parça çizim, ödeme süresi ve süresi dolan ayırma kararları ile iki ders (bağlantı); `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-25] ingest | işletme ekranları (oyuncu ekranları oturumunun devamı)
- Kaynak: `wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-25.jsonl` (aynı oturumun uzayan hâli, oturum sürerken alınan kopya)
- Yeni: `wiki/decisions/2026-12-25-isletme-ekranlari-kurallari.md`
- Güncellenen: `wiki/sources/sessions/2026-12-25-oyuncu-ekranlari-oturumu.md`, `wiki/decisions/2026-12-25-odemeden-cikinca-saat-bosalir.md`; bağlantı için parça parça çizim, onay öncesi sahip, telefon biçimi, saha yetkileri, dolu saat ve çalışma saati kararları; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-26] ingest | yönetici ekranları (oyuncu ekranları oturumunun devamı)
- Kaynak: `wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26.jsonl` (aynı oturumun uzayan hâli, oturum sürerken alınan kopya)
- Yeni: `wiki/decisions/2026-12-26-yonetici-ekranlari-kurallari.md`
- Güncellenen: `wiki/sources/sessions/2026-12-25-oyuncu-ekranlari-oturumu.md`; bağlantı için parça parça çizim, şikâyet, ilan bildirimi, tek yönetici, askıya alma ve onay öncesi sahip kararları; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-26] ingest | hata yazıları ve bildirim metinleri (oyuncu ekranları oturumunun devamı)
- Kaynak: `wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-2.jsonl` (aynı oturumun uzayan hâli, oturum sürerken alınan kopya)
- Yeni: `wiki/decisions/2026-12-26-sunucu-hatasi-ve-oturum-dusmesi.md`, `wiki/decisions/2026-12-26-bildirim-metinleri.md`
- Güncellenen: `wiki/sources/sessions/2026-12-25-oyuncu-ekranlari-oturumu.md`, `wiki/decisions/2026-12-24-baglanti-hatasi-ve-secim-pencereleri.md`; bağlantı için Render ve Neon, oturum kaydı, ilan bildirimi, Firebase ve askıya alma kararları; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-26] ingest | 2. parçanın eksik ölçüleri (oyuncu ekranları oturumunun devamı)
- Kaynak: `wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-3.jsonl` (aynı oturumun uzayan hâli, oturum sürerken alınan kopya)
- Yeni: `wiki/decisions/2026-12-26-ikinci-parca-olcu-ayrintilari.md`
- Güncellenen: `wiki/sources/sessions/2026-12-25-oyuncu-ekranlari-oturumu.md`; bağlantı için seçim penceresi ve saha gezme kararları; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-26] ingest | geçiş şeması, küçük telefon ve tablet (oyuncu ekranları oturumunun devamı)
- Kaynak: `wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-4.jsonl` (aynı oturumun uzayan hâli, oturum sürerken alınan kopya)
- Yeni: `wiki/decisions/2026-12-26-ekranlar-arasi-gecisler.md`, `wiki/decisions/2026-12-26-kucuk-telefon-ve-tablet.md`
- Güncellenen: `wiki/sources/sessions/2026-12-25-oyuncu-ekranlari-oturumu.md`; bağlantı için 24 ekran, girişsiz gezinme, çalışan daveti, oturum kaydı, hesap ekranları, işletme ekranları, bildirim metinleri ve ölçü kararları; `wiki/topics/arayuz.md`, `wiki/index.md`

## [2026-12-26] ingest | prompt şablonu ve listesi oturumu
- Kaynak: `wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26.jsonl` (oturum sürerken alınan ikinci kopya; ilki `wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.jsonl`)
- Yeni: `wiki/sources/sessions/2026-12-26-prompt-sablonu-ve-listesi-oturumu.md`, `wiki/decisions/2026-12-26-prompt-sablonu.md`, `wiki/decisions/2026-12-26-prompt-sirasi.md`, `wiki/decisions/2026-12-26-davet-ekrani-iki-adim.md`
- Güncellenen: `wiki/decisions/2026-12-24-docs-modules-kaldirildi.md`; bağlantı için çalışan daveti, hesap ekranları, saha gezme ve ekran geçişleri kararları; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-26] ingest | 00–12 numaralı prompt'lar (prompt şablonu ve listesi oturumunun devamı)
- Kaynak: `wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl` ve `wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-3.jsonl` (aynı oturumun uzayan hâli, oturum sürerken alınan kopyalar; ikincisi onayı da içerir)
- Yeni: `wiki/decisions/2026-12-26-once-promptlar-sonra-kod.md`, `wiki/decisions/2026-12-26-giris-engeli-yazilari.md`, `wiki/decisions/2026-12-26-bildirim-okundu-kurali.md`, `wiki/decisions/2026-12-26-calisma-saati-gecis-gunu.md`, `wiki/decisions/2026-12-26-yayinda-olmayan-sahaya-telefon-rezervasyonu.md`, `wiki/decisions/2026-12-26-hesap-ve-oturum-ayrintilari.md`, `wiki/decisions/2026-12-26-isletme-saha-ve-takvim-ayrintilari.md`, `wiki/decisions/2026-12-26-teknik-altyapi-ayrintilari.md`, `wiki/lessons/turkce-dil-ayari-kutuphaneyi-bozar.md`, `wiki/lessons/prompt-yazarken-gecici-projede-denenir.md`
- Güncellenen: `wiki/sources/sessions/2026-12-26-prompt-sablonu-ve-listesi-oturumu.md`; içerik için veri modeli, Render ve Neon, arama ve sıralama, tamamlanmamış kayıt ve prompt sırası kararları; bağlantı için gece saatleri, dolu saat, çalışma saati geçmişi, 14 gün sınırı, Firebase, fotoğraflar, oturum kaydı, hesap ekranları, işletme ekranları, sunucu hatası ve bildirim metinleri kararları ile doküman tutarlılığı dersi; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-27] ingest | 13–31 numaralı prompt'lar (prompt şablonu ve listesi oturumunun devamı)
- Kaynak: `wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl` ve `wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27-2.jsonl` (aynı oturumun uzayan hâli, oturum sürerken alınan kopyalar; ikincisi onayı da içerir)
- Yeni: `wiki/decisions/2026-12-26-calisma-saatleri-secilen-tarihe-gore.md`, `wiki/decisions/2026-12-26-saha-saatleri-ve-takvim-ekrani-ayrintilari.md`, `wiki/decisions/2026-12-27-davet-kabul-engelleri.md`, `wiki/decisions/2026-12-27-kodu-gitmeyen-davetli.md`, `wiki/decisions/2026-12-27-suren-mac-yazisi.md`, `wiki/decisions/2026-12-27-isletme-ve-saha-ekranlari-ayrintilari.md`, `wiki/decisions/2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari.md`, `wiki/decisions/2026-12-27-degerlendirme-ve-ilan-ayrintilari.md`, `wiki/decisions/2026-12-27-davet-ve-calisan-ayrintilari.md`
- Güncellenen: `wiki/sources/sessions/2026-12-26-prompt-sablonu-ve-listesi-oturumu.md`; içerik için iki adımlı davet, ilan kapanınca bildirim, kabul edilen oyuncuyu çıkarma ve ödemeden çıkış kararları ile geçici projede deneme dersi; bağlantı için çalışan daveti, oyuncu ilanı, yorum, iptal sınırı, işletme ekranları, işletme saha ve takvim ayrıntıları, çalışma saati geçmişi, bildirim metinleri, bildirimin okunması, oyuncu ekranları, saha gezme, askıya alma, Brevo, fotoğraflar ve ekran geçişleri kararları; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-28] ingest | 32–39 numaralı prompt'lar ve kapanan iki soru
- Kaynak: `wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl` (oturum sürerken alınan ikinci kopya, onayı da içerir; ilki `wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.jsonl`)
- Yeni: `wiki/sources/sessions/2026-12-28-son-promptlar-oturumu.md`, `wiki/lessons/sonuc-kontrol-edilmeden-dogru-sayilmaz.md`, `wiki/decisions/2026-12-27-kullanici-ve-sikayet-ayrintilari.md`, `wiki/decisions/2026-12-27-rapor-ayrintilari.md`, `wiki/decisions/2026-12-27-bildirim-izni-ilk-giristen-sonra.md`, `wiki/decisions/2026-12-27-telefon-bildirimi-ve-apk-ayrintilari.md`, `wiki/decisions/2026-12-27-teslim-ve-uctan-uca-deneme.md`, `wiki/decisions/2026-12-28-saatler-uygulama-one-gelince-yenilenir.md`, `wiki/decisions/2026-12-28-mac-baslasa-da-odeme-alinir.md`, `wiki/decisions/2026-12-28-selenium-testleri-ayri-projede.md`
- Güncellenen: içerik için son dakika satışı, takvim ekranı ayrıntıları, arama ve ödeme ayrıntıları ve önce prompt'lar sonra kod kararları ile geçici projede deneme dersi; bağlantı için Render ve Neon, ödeme süresi, Firebase, bildirimin okunması, tema, askıya alma, şikâyet, yönetici ekranları, ilan ayrıntıları, çalışma saati geçmişi, işletme ekranları, yazım biçimleri, teknik altyapı ve küçük telefon kararları ile önceki oturum özeti; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-29] ingest | mobil temel ve hesap ekranları oturumu
- Kaynak: `wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl` (oturum sürerken alınan kopya)
- Yeni: `wiki/sources/sessions/2026-12-29-mobil-temel-ve-hesap-oturumu.md`, `wiki/decisions/2026-12-28-kod-asamasi-duzeni.md`, `wiki/decisions/2026-12-29-mobil-altyapi-ve-form-ayrintilari.md`
- Güncellenen: içerik için önce prompt'lar sonra kod ile sunucu hatası kararları, sonuç kontrolü ve geçici projede deneme dersleri; bağlantı için prompt sırası, Selenium, teknik altyapı, hesap ve oturum ayrıntıları ve Supabase kontrol noktası kararları; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-30] ingest | işletme ve oyuncu ekranları oturumu
- Kaynak: `wiki/raw/sessions/cade9c1d-c0db-4df9-9ae8-5a7c838e5243.2026-12-30.jsonl` (oturum sürerken alınan ikinci kopya, onayı da içerir; ilki `wiki/raw/sessions/cade9c1d-c0db-4df9-9ae8-5a7c838e5243.jsonl`)
- Yeni: `wiki/sources/sessions/2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu.md`, `wiki/decisions/2026-12-30-isletme-ekranlari-kod-ayrintilari.md`, `wiki/decisions/2026-12-30-oyuncu-ekranlari-kod-ayrintilari.md`
- Güncellenen: içerik için kod aşaması düzeni kararı ve geçici projede deneme dersi; bağlantı için işletme ve saha ekranları, saha saatleri ve takvim, arama ve ödeme ayrıntıları kararları ile önceki mobil oturumun özeti; `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2026-12-30] ingest | telefonda yapılacaklar listesi
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175` (kullanıcının isteği; oturumun kararları işlenmedi)
- Güncellenen: `wiki/topics/acik-kararlar.md` — telefon adımları "Telefonda yapılacaklar" altında prompt prompt toplandı, 23, 25 ve 28 eklendi; üçünün denenmeyenleri kendi başlıklarına yazıldı

## [2026-12-30] ingest | 29'un telefon adımları
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175` (oturumun kararları işlenmedi)
- Güncellenen: `wiki/topics/acik-kararlar.md` — 29'un adımları ve denenmeyenleri eklendi, 28'deki "29 yazılana kadar" notları kaldırıldı

## [2026-12-31] ingest | 31'in telefon adımları
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175` (oturumun kararları işlenmedi)
- Güncellenen: `wiki/topics/acik-kararlar.md` — 31'in adımları ve denenmeyenleri eklendi; 14, 15, 16, 23 ve 25'in çalışan adımlarındaki "31'i bekler" işaretleri kaldırıldı

## [2026-12-31] ingest | 34'ün telefon adımları
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175` (oturumun kararları işlenmedi)
- Güncellenen: `wiki/topics/acik-kararlar.md` — 34'ün adımları ve denenmeyenleri eklendi; 23'ün askıdaki sahip adımındaki "34'ü bekler" işareti kaldırıldı

## [2026-12-31] ingest | 23, 25, 28, 29, 31 ve 34'ün kararları
- Kaynak: `wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl` (oturum sürüyor, 00:58'e kadar)
- Yeni: `wiki/decisions/2026-12-29-uygulama-ek-ayarsiz-canli-adrese-baglanir.md`, `wiki/decisions/2026-12-30-ilan-sahibi-numaraya-dokunarak-arar.md`, `wiki/decisions/2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari.md`, `wiki/decisions/2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari.md`
- Güncellenen: `wiki/sources/sessions/2026-12-29-mobil-temel-ve-hesap-oturumu.md`, `wiki/decisions/2026-12-28-kod-asamasi-duzeni.md`, `wiki/lessons/prompt-yazarken-gecici-projede-denenir.md`, `wiki/topics/arayuz.md`, `wiki/topics/acik-kararlar.md` — bulunamayan rezervasyonun yazısı açık karar olarak eklendi
- Yalnız bağlantı eklenen: sekiz karar sayfası ve `wiki/sources/sessions/2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu.md`

## [2026-12-31] ingest | 35'in telefon adımları
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175` (35'in kararları işlenmedi)
- Güncellenen: `wiki/topics/acik-kararlar.md` — 35'in adımları ve denenmeyenleri eklendi

## [2026-12-31] ingest | 37'nin telefon adımları
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175` (37'nin kararları işlenmedi)
- Güncellenen: `wiki/topics/acik-kararlar.md` — 37'nin adımları ve denenmeyenleri eklendi

## [2026-12-31] ingest | 38'in telefon adımları
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175` (38'in kararları işlenmedi)
- Güncellenen: `wiki/topics/acik-kararlar.md` — 38'in hazırlığı, adımları ve denenmeyenleri eklendi

## [2026-12-31] ingest | 35, 37 ve 38'in kararları
- Kaynak: `wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-4.jsonl` (oturum sürüyor, 21:07'ye kadar)
- Yeni: `wiki/decisions/2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari.md`
- Güncellenen: `wiki/sources/sessions/2026-12-29-mobil-temel-ve-hesap-oturumu.md`, `wiki/decisions/2026-12-28-kod-asamasi-duzeni.md`, `wiki/lessons/prompt-yazarken-gecici-projede-denenir.md`, `wiki/topics/arayuz.md`, `wiki/index.md`
- Yalnız bağlantı eklenen: dört karar sayfası ve `wiki/topics/acik-kararlar.md`

## [2026-12-31] ingest | 39'un kalan adımları
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175` (39'un kararları işlenmedi)
- Güncellenen: `wiki/topics/acik-kararlar.md` — 39'un adımları ve denenmeyenleri eklendi, deponun herkese açık olduğu yazıldı

## [2026-12-31] ingest | deponun herkese açık kalması
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/decisions/2026-12-27-teslim-ve-uctan-uca-deneme.md` — karar eklendi; `wiki/topics/acik-kararlar.md` — soru kapandı

## [2026-12-31] ingest | imzalı APK
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — imzalı APK derlendi; kurulum, 38 ve 39 adımları güncellendi

## [2027-01-01] ingest | telefon denemesi, 1. tur
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 13 bitti ve kaldırıldı; 14, 15 ve 16'da yalnız çalışan adımları kaldı

## [2027-01-01] ingest | telefon denemesi, 2. tur
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 14, 15 ve 16 bitti ve kaldırıldı; 31'in ilk üç adımı kaldırıldı

## [2027-01-01] ingest | SahaBul-Web: web, pipeline, Selenium ve AI Agent
- Kaynak: oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`
- Yeni: `wiki/sources/sessions/2027-01-01-sahabul-web-oturumu.md`, `wiki/topics/sahabul-web.md`, `wiki/decisions/2026-12-28-tek-backend-sahabul-web-deposunda.md`, `wiki/decisions/2026-12-30-web-arayuzu-react-ile.md`, `wiki/decisions/2026-12-30-test-turleri-ve-pipeline-sirasi.md`, `wiki/decisions/2027-01-01-ai-agent-eksik-testleri-yazar.md`, `wiki/lessons/test-sonucu-saate-ve-internete-bagli-kalmaz.md`
- Güncellenen: `wiki/topics/acik-kararlar.md` — SahaBul-Web'de kalanlar eklendi, Neon'da sıralama ve Testcontainers maddeleri kapandı; bağlantı için `2026-12-18-backend-spring-boot`, `2026-12-19-render-ve-neon-ucretsiz-plan`, `2026-12-24-yirmi-dort-ekran`, `2026-12-28-kod-asamasi-duzeni`, `2026-12-28-selenium-testleri-ayri-projede`; `wiki/index.md`

## [2027-01-01] ingest | telefon denemesi, 3. tur
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 20, 21 ve 22 bitti ve kaldırıldı; 23'te yalnız sahibi askıdaki işletmenin adımı kaldı

## [2027-01-01] ingest | SahaBul-Web: ajanın gerçek Gemini denemesi ve pipeline aşaması
- Kaynak: oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`
- Güncellenen: `wiki/topics/acik-kararlar.md`, `wiki/decisions/2027-01-01-ai-agent-eksik-testleri-yazar.md` — deneme sonuçları, yanlış alarma karşı eklenen kontrol

## [2027-01-01] ingest | telefon denemesi, 4. tur
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 28 ve 29 bitti ve kaldırıldı; 31'de yalnız çalışanı çıkarma adımı kaldı

## [2027-01-01] ingest | telefon denemesi, 5. tur
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 25 ve 35 bitti ve kaldırıldı; yorumlardaki küçük eksik ayrı başlığa taşındı

## [2027-01-01] ingest | emülatörde büyük yazı ve yan çevirme
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 05'in iki bakışı Android 14 emülatöründe geçti ve kaldırıldı; 39'da en büyük yazı için üç rol kaldı

## [2027-01-01] ingest | telefon denemesi, 6. tur
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 23, 31, 34 ve 37 bitti ve kaldırıldı; 38'de yalnız bildirim izni verilmeyen kurulum kaldı

## [2027-01-01] ingest | v1.0.0 yayını ve telefon denemesi, 7. turun ilk kısmı
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 38 bitti ve kaldırıldı; 39'da uyuyan backend, yorum senaryosu, görünüm ve simge kaldı

## [2027-01-01] ingest | SahaBul-Web: ajanın GitHub'daki çalışması ve kalan web ekranları (2.5–3.10)
- Kaynak: `wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-3.jsonl`
- Yeni: `wiki/decisions/2027-01-01-web-ekranlari-ayrintilari.md`, `wiki/lessons/arka-plandaki-is-testi-kilitler.md`
- Güncellenen: `wiki/sources/sessions/2027-01-01-sahabul-web-oturumu.md`, `wiki/decisions/2027-01-01-ai-agent-eksik-testleri-yazar.md`, `wiki/decisions/2026-12-30-test-turleri-ve-pipeline-sirasi.md`, `wiki/decisions/2026-12-30-web-arayuzu-react-ile.md`, `wiki/decisions/2026-12-28-saatler-uygulama-one-gelince-yenilenir.md`, `wiki/lessons/test-sonucu-saate-ve-internete-bagli-kalmaz.md`, `wiki/topics/sahabul-web.md`, `wiki/topics/acik-kararlar.md`, `wiki/index.md`

## [2027-01-01] ingest | uygulama simgesi ve Android 7.0
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 39'un simge adımı kapandı, Android 7.0'da backend bağlantısı eklendi

## [2027-01-01] ingest | uyuyan backend ve Android 7.0'da bağlantı
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 39'da T11 ve Android 7.0 kapandı; yorum senaryosu ve görünüm kaldı

## [2027-01-01] ingest | telefon denemesi, 7. tur ve oyuncunun görünüm kontrolü
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 39'un bütün senaryoları kapandı; görünümde üç rol kaldı

## [2027-01-01] ingest | SahaBul-Web: ajan zaten sınanana test yazmaz, pull request #4 ve #5
- Kaynak: `wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-4.jsonl`
- Güncellenen: `wiki/decisions/2027-01-01-ai-agent-eksik-testleri-yazar.md`, `wiki/lessons/test-sonucu-saate-ve-internete-bagli-kalmaz.md`, `wiki/sources/sessions/2027-01-01-sahabul-web-oturumu.md`, `wiki/topics/acik-kararlar.md`, `wiki/topics/sahabul-web.md`, `wiki/index.md`

## [2027-01-01] ingest | görünüm kontrolü ve mobil prompt'ların bitmesi
- Kaynak: oturum `0a581563-d590-436a-a870-a1de28c9e175`
- Güncellenen: `wiki/topics/acik-kararlar.md` — 39 "Uygulandı" oldu, telefon listesi kaldırıldı; backend'in canlı denemelerinden iki ayrıntı kaldı

## [2027-01-02] ingest | 03'ün son pipeline denemesi
- Kaynak: oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`
- Güncellenen: `wiki/topics/acik-kararlar.md` — yayın hattının son denemesi kapandı ve kaldırıldı; `wiki/decisions/2026-12-30-test-turleri-ve-pipeline-sirasi.md`, `wiki/index.md`

## [2027-01-02] ingest | 39, yayın, telefon turları ve teslim öncesi kontroller
- Kaynak: `wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl`
- Yeni: `wiki/decisions/2027-01-02-runbook-durum-tutmaz.md`, `wiki/lessons/wifi-adres-sorgusu-baglantiyi-keser.md`
- Güncellenen: `wiki/sources/sessions/2026-12-29-mobil-temel-ve-hesap-oturumu.md`, `wiki/topics/acik-kararlar.md` — Supabase ve bulunamayan rezervasyon kapandı; `wiki/decisions/` altında `2026-12-18-backend-spring-boot`, `2026-12-19-supabase-kontrol-noktasi`, `2026-12-19-render-ve-neon-ucretsiz-plan`, `2026-12-26-prompt-sirasi`, `2026-12-27-telefon-bildirimi-ve-apk-ayrintilari`, `2026-12-27-teslim-ve-uctan-uca-deneme`, `2026-12-28-kod-asamasi-duzeni`, `2026-12-28-tek-backend-sahabul-web-deposunda`, `2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari`; `wiki/index.md`

## [2027-01-02] ingest | SahaBul-Web: titreme, eski kalan sayfa, ajanın yanlış iddiası ve canlı deneme
- Kaynak: `wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-02.jsonl`
- Yeni: `wiki/lessons/yeni-yayin-tarayicida-eski-kalabilir.md`
- Güncellenen: `wiki/topics/acik-kararlar.md` — web arayüzünün canlı denemesi kapandı; `wiki/topics/sahabul-web.md`, `wiki/sources/sessions/2027-01-01-sahabul-web-oturumu.md`, `wiki/lessons/sonuc-kontrol-edilmeden-dogru-sayilmaz.md`, `wiki/decisions/` altında `2027-01-01-ai-agent-eksik-testleri-yazar`, `2027-01-01-web-ekranlari-ayrintilari`, `2026-12-30-web-arayuzu-react-ile`, `2026-12-30-test-turleri-ve-pipeline-sirasi`; `wiki/index.md`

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

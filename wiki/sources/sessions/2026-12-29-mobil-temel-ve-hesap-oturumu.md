---
tur: kaynak
durum: tamamlandi
guncelleme: 2027-01-02
tags: [pdd, mobil, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-3.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-4.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
oturum: 0a581563-d590-436a-a870-a1de28c9e175
ajan: claude-code
---

# Mobil temel, hesap, 23–39 ve teslim hazırlığı oturumu

> Kod aşaması başladı; mobil temel ve hesap ekranları yazılıp denendi, sonra kalan ekranlar yazıldı, imzalı APK yayınlandı ve hepsi telefonda denendi.

## Amaç
[RUNBOOK'taki](../../../docs/prompts/RUNBOOK.md) mobil prompt'ları sırayla uygulamak. Backend'i başka bir agent ayrı projede yazıyor.

## Ne yapıldı
- 00'ın mobil kısmı, 04, 05 ve 07 uygulandı; dördü de listede "Uygulandı".
- 393 test geçiyor, analiz temiz, APK canlı adresle derleniyor.
- Uygulamanın API kodu canlı backend'e boş ve oturumsuz isteklerle denendi; hata kodları, alan adları ve yazılar uydu.
- Kullanıcı kayıt, giriş, oturumun sürmesi, uçak modunda açılış, çıkış, parola sıfırlama ve tema değişimini kendi telefonunda denedi, hepsinin geçtiğini söyledi.
- Kod yazarken çıkan kararlar prompt'lara işlendi.
- 13 ve 14'ün ilk kodu burada yazıldı. 15, 16 ve 20–22 başka bir oturumda yazıldı: [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]].
- Uygulama ek ayar olmadan canlı backend'e bağlanır oldu; telefonda düz `flutter run` ile denendi.
- 23, 25, 28, 29, 31 ve 34'ün kodu ve testleri yazıldı. 1.600 test geçiyor, analiz temiz, APK derleniyor.
- Bu altı prompt canlıda yalnız oturumsuz isteklerle denendi; hesapla ve telefonda denenmedi, listede "Yazıldı" duruyor.
- Kullanıcı 34'e kadar olan işleri commit etti.
- 35, 37 ve 38'in kodu ve testleri yazıldı; 24 ekranın hepsi bitti. 1.865 test geçiyor, analiz temiz, APK derleniyor.
- Bu üçü de canlıda yalnız oturumsuz isteklerle denendi, listede "Yazıldı" duruyor. Kullanıcı 38'e kadar olan işleri commit etti.
- 39 yazıldı: bütün ekranları altı boyutta ve her durumda açan test, uygulama simgesi, imza ayarı, README. 2.317 test geçiyor.
- İmzalı APK derlendi, kullanıcı GitHub'da `v1.0.0` olarak yayınladı. Kullanıcı yedi turda telefonda denedi; bütün mobil prompt'lar 2027-01-01'de bitti.
- Görünüm, dört rolle emülatörde büyük yazı, dar ekran, tablet ve karanlık temada kontrol edildi. Simge ve canlı bağlantı Android 7.0'da da denendi.
- Prompt'lar ve kabul kriterleri iki deponun kodu ve testleriyle karşılaştırıldı: davranış farkı çıkmadı, 12 küçük madde listelendi ve 2 Ocak'ta düzeltildi. Backend'in 1.434 birim ve entegrasyon testi geçti.
- `docs/`'un tek başına projeyi kurdurmaya yetip yetmediği incelendi: [[2027-01-02-runbook-durum-tutmaz]].
- Ders gereksinimleri kod, test ve canlı üzerinden tek tek kontrol edildi, hepsi karşılanıyor.
- Kayıt oturum sürerken alındı, 2027-01-02 11:12'ye kadar olan kısmı içerir.

## Önemli prompt'lar ve sonuçları
| İstenen | Çıkan | Yapılan düzeltme |
|---|---|---|
| Kuralları vererek kod aşamasını başlat, [00](../../../docs/prompts/00-project-setup.md) ile başla | Boş uygulama; telefonda açılışı kullanıcı denedi | Gerekmedi |
| [04'e](../../../docs/prompts/04-mobile-foundation.md) geç | Tema, yönlendirme, API istemcisi | Deneme kodundaki iki yönlendirme hatası yeni kodda düzeltildi |
| [05'e](../../../docs/prompts/05-mobile-components.md) başla, bitince dur | 74 ortak bileşen; agent prompt'ta yazmayan yedi karar verdi | Kullanıcı kararları ilgili satırlara işletti |
| "Taşı, 05'i de tamamla" | `Formats.today()` 13'e taşındı | Sonraki modellerle çakışan iki sınıf adı değişti |
| [07'yi](../../../docs/prompts/07-account-screens.md) yap, sonra dur | Dört hesap ekranı ve süren oturum | Canlıda ve telefonda denenmeden durum değişmedi |
| Kararları işle, telefona kur | Güncel prompt'lar ve telefondaki uygulama | "Yeniden dene" kuralı için eksik test eklendi |
| "Hepsi oluyor" | Agent 07'yi kapattı | Telefon kayıtları iki kriterin denenmediğini gösterince geri aldı; kullanıcı yeniden denedi |
| Uygulama düz `flutter run` ile de açılsın | Koddaki varsayılan canlı adres | 04, 39, mimari ve RUNBOOK düzeltildi |
| Telefonda yapılacakları prompt prompt kaydet, [25'e](../../../docs/prompts/25-review-screens.md) başla | Açık kararlarda telefon listesi; yorum ekranları | Aynı anda başlatılan iki test takıldı, kullanıcı tek tek çalıştırttı |
| [28'e](../../../docs/prompts/28-ad-list-screens.md) başla | İlan listesi ve ilan açma | Testlerin bulduğu iki hata düzeltildi |
| [29'a](../../../docs/prompts/29-ad-detail-screen.md) başla | İlan ayrıntısı | docs/05 ile prompt çelişti, kullanıcıya soruldu |
| [31'e](../../../docs/prompts/31-employee-screens.md), sonra [34'e](../../../docs/prompts/34-user-management-screen.md) başla | Çalışanlar, davet ve Kullanıcılar ekranları | Boş listede kalan eski yazı düzeltildi |
| [35'e](../../../docs/prompts/35-complaint-screens.md) başla, telefon adımlarını açık kararlarda tut | Şikâyet penceresi ve Şikâyetler | Prompt 22'nin bir maddesinin testi yoktu, eklendi |
| [37'ye](../../../docs/prompts/37-report-screen.md) başla | Raporlar | Dar ekranda kesilen gün adı düzeltildi |
| [38'e](../../../docs/prompts/38-notification-screen.md) başla | Bildirimler ve telefon bildiriminin kodu | Takılan açılış testi ve ekran okuyucunun birleştirdiği başlık düzeltildi |
| [39'a](../../../docs/prompts/39-release.md) başla | Son test, simge, imza ayarı, README | Tablette fotoğrafın üstündeki düğmeler kenarda kalıyordu, düzeltildi |
| "Ben her şeyi yapıcam, sadece ne yapmam gerektiğini söyle" | Yedi turluk telefon listesi | Kullanıcının isteğiyle ikinci telefon yerine emülatör kuruldu |
| Farkları listele, onaylarsam düzelt | Mobil ve backend için 12 madde | Kullanıcı hepsini onayladı, 2 Ocak'ta düzeltildi |
| Yalnız `docs/` ile aynı proje çıkar mı? | Dört küçük eksik | Üçü düzeltildi, biri böyle kaldı |

## Kararlar
- Kullanıcının verdiği: [[2027-01-02-runbook-durum-tutmaz]]
- Kullanıcının verdiği: [[2026-12-28-kod-asamasi-duzeni]]
- Kullanıcının verdiği: [[2026-12-29-uygulama-ek-ayarsiz-canli-adrese-baglanir]], [[2026-12-30-ilan-sahibi-numaraya-dokunarak-arar]]
- Agent'ın verip kullanıcının prompt'lara işlettiği: [[2026-12-29-mobil-altyapi-ve-form-ayrintilari]]
- Agent'ın verip kullanıcının özet olarak onayladığı: [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]], [[2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari]], [[2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari]]

## Sorunlar
- Telefon denemesi eksikken 07 "Uygulandı" yapıldı: [[sonuc-kontrol-edilmeden-dogru-sayilmaz]].
- 04, 05 ve 07'de bozulan 270 kuralın 24'ü, 23–34'te bozulan 486 kuralın 16'sı, 35–38'de bozulan 253 kuralın 3'ü ilk seferde yakalanmadı: [[prompt-yazarken-gecici-projede-denenir]].
- Aynı anda çalışan iki `flutter test` önbellekte çakışıp takıldı: [[2026-12-28-kod-asamasi-duzeni]].
- İnternet varken "Bağlantı kurulamadı" çıktı: [[wifi-adres-sorgusu-baglantiyi-keser]].
- Uyuyan backend'in ilk cevabı 54 saniye sürdü, 30 saniyelik test süresi yetmedi. Deneme backend uyanıkken yinelendi.

## Açık konular
- Sunum günü yapılacaklar: [[acik-kararlar]].

## Bağlantılar
- [[2026-12-28-son-promptlar-oturumu]] — önceki oturum, prompt aşamasının sonu
- [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]] — arada yazılan 15, 16 ve 20–22'nin oturumu
- [[arayuz]] — yazılan ekranların kuralları

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-28 23:11 – 2027-01-02 11:12

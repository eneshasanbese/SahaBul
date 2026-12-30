---
tur: kaynak
durum: tamamlandi
guncelleme: 2026-12-29
tags: [pdd, mobil, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
oturum: 0a581563-d590-436a-a870-a1de28c9e175
ajan: claude-code
---

# Mobil temel ve hesap ekranları oturumu

> Kod aşaması başladı; mobil uygulamanın temeli, ortak bileşenleri ve hesap ekranları yazılıp denendi.

## Amaç
[RUNBOOK'taki](../../../docs/prompts/RUNBOOK.md) mobil prompt'ları sırayla uygulamak. Backend'i başka bir agent ayrı projede yazıyor.

## Ne yapıldı
- 00'ın mobil kısmı, 04, 05 ve 07 uygulandı; dördü de listede "Uygulandı".
- 393 test geçiyor, analiz temiz, APK canlı adresle derleniyor.
- Uygulamanın API kodu canlı backend'e boş ve oturumsuz isteklerle denendi; hata kodları, alan adları ve yazılar uydu.
- Kullanıcı kayıt, giriş, oturumun sürmesi, uçak modunda açılış, çıkış, parola sıfırlama ve tema değişimini kendi telefonunda denedi, hepsinin geçtiğini söyledi.
- Kod yazarken çıkan kararlar prompt'lara işlendi.
- 07'nin kodu ve prompt düzeltmeleri commit edilmedi.
- Kayıt oturum sürerken alındı, 2026-12-29 10:50'ye kadar olan kısmı içerir.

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

## Kararlar
- Kullanıcının verdiği: [[2026-12-28-kod-asamasi-duzeni]]
- Agent'ın verip kullanıcının prompt'lara işlettiği: [[2026-12-29-mobil-altyapi-ve-form-ayrintilari]]

## Sorunlar
- Telefon denemesi eksikken 07 "Uygulandı" yapıldı: [[sonuc-kontrol-edilmeden-dogru-sayilmaz]].
- Bozulan 270 kuralın 24'ü ilk seferde yakalanmadı: [[prompt-yazarken-gecici-projede-denenir]].
- Uyuyan backend'in ilk cevabı 54 saniye sürdü, 30 saniyelik test süresi yetmedi. Deneme backend uyanıkken yinelendi.

## Açık konular
- Supabase'e bir kez bakılacak zaman geldi; telefonda kalan denemeler: [[acik-kararlar]].
- Sıradaki mobil prompt [13](../../../docs/prompts/13-business-screens.md); kullanıcı henüz başlatmadı.

## Bağlantılar
- [[2026-12-28-son-promptlar-oturumu]] — önceki oturum, prompt aşamasının sonu
- [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]] — sonraki mobil oturum
- [[arayuz]] — yazılan ekranların kuralları

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-28 23:11 – 2026-12-29 10:50

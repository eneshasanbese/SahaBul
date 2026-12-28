---
tur: kaynak
durum: tamamlandi
guncelleme: 2026-12-28
tags: [pdd, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.jsonl
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
oturum: fb2ea14f-1cce-4689-beab-10ff9b9bcf1e
ajan: claude-code
---

# Son prompt'lar oturumu

> 32–39 numaralı prompt'lar yazıldı, kalan iki soru kapandı ve prompt aşaması bitti.

## Amaç
[Listede](../../../docs/prompts/RUNBOOK.md) kalan prompt'ları yazmak ve kod aşamasından önce açık soru bırakmamak.

## Ne yapıldı
- 32–39 numaralı prompt'lar yazıldı; listede "Yazılacak" satır kalmadı.
- Her prompt depo dışındaki geçici projede denendi, kurallar bilerek bozulup testlerin yakaladığı görüldü. `backend/` ve `mobile/` boş kaldı.
- Açık duran saatlerin yenilenmesi ve başlamış maçın ödenmesi karara bağlandı; 16, 18, 21 ve 22 numaralı prompt'lar buna göre değişti.
- Uygulama simgesi çizildi; deneme anahtarıyla imzalı APK üretildi.
- Gerçek telefon, yayındaki backend, Testcontainers, gerçek Firebase projesi ve GitHub Releases denenmedi.
- Commit yapılmadı. Kayıt oturum sürerken iki kez alındı; ikincisi özetin onaylandığı ana kadar olan kısmı içerir.

## Önemli prompt'lar ve sonuçları
| İstenen | Çıkan | Yapılan düzeltme |
|---|---|---|
| [32'ye](../../../docs/prompts/32-user-management-api.md) geç; örnek olarak 30'a bak | Prompt ve askıyı etkisiz bırakan üç hata | Ortak kilit kuralı mimariye, testleri 06, 26 ve 30'a yazıldı |
| 33 ve 34'e geç | İki prompt | Gerekmedi |
| 35'e geç | Prompt; liste, arama değişince eski kaydırma yerinden açılıyordu | 05 düzeltildi, beş prompt bu kurala bağlandı |
| 36 ve 37 için "Devam et" | Rapor hesabı ve ekranı; rastgele dolu iki sahanın raporu takvimle aynı çıktı | Gerekmedi |
| 38'e geç | Agent önce üç soru sordu | Kullanıcı açıkken gelen bildirimde öneri yerine "Yalnız rozet"i seçti |
| 39'a geç | Agent dört soru sordu; kullanıcı testleri başka projede yazacağını söyleyip hangisini seçeceğini sordu | Agent farkı açıklayıp soruyu yeniden sordu |
| "sorular nelerdir" | İki açık soru seçenekleriyle anlatıldı | Kullanıcı "1A 2A" dedi, kurallar dokümanlara işlendi |

## Kararlar
- Kullanıcının verdikleri: [[2026-12-27-bildirim-izni-ilk-giristen-sonra]], [[2026-12-27-teslim-ve-uctan-uca-deneme]], [[2026-12-28-saatler-uygulama-one-gelince-yenilenir]], [[2026-12-28-mac-baslasa-da-odeme-alinir]], [[2026-12-28-selenium-testleri-ayri-projede]]
- Agent'ın verip kullanıcının topluca onayladıkları: [[2026-12-27-kullanici-ve-sikayet-ayrintilari]], [[2026-12-27-rapor-ayrintilari]], [[2026-12-27-telefon-bildirimi-ve-apk-ayrintilari]]

## Sorunlar
- Agent bir kez başarısız derlemeyi başarılı bildirdi: [[sonuc-kontrol-edilmeden-dogru-sayilmaz]].
- Denemeler önceki prompt'larda da hata buldu: [[prompt-yazarken-gecici-projede-denenir]].
- Agent her teslim mesajında wiki'yi önerdi, ingest yine sekiz prompt bitince yapıldı.

## Açık konular
- Yayında, gerçek telefonda ve teslimden önce bakılacaklar: [[acik-kararlar]].
- Kod aşaması [00 numaralı prompt'la](../../../docs/prompts/00-project-setup.md) başlar; kullanıcı henüz başlatmadı.

## Bağlantılar
- [[2026-12-26-prompt-sablonu-ve-listesi-oturumu]] — önceki oturum, 00–31 numaralı prompt'lar
- [[arayuz]] — bu oturumda eklenen ekran kurallarının konusu

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 16:57 – 2026-12-28 21:47

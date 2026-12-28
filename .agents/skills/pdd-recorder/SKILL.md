---
name: pdd-recorder
description: SahaBul'da bir modül veya özellik bittiğinde, sohbette alınan kararları ve gerçek kod değişikliklerini docs/ altındaki nihai PDD dokümanlarına ve docs/prompts/ altındaki uygulanabilir prompt'lara dönüştürmek için kullanılır. Amaç, projeyi ilk kez gören birinin yalnız docs/ ile kendi yapay zekâsına aynı sistemi kurdurabilmesidir. "pdd kaydet", "promptu derle", "pdd-recorder" dendiğinde de uygulanır. Sohbet geçmişini veya karar gerekçesini saklamak için kullanılmaz; o iş wiki-ingest'indir.
---

# PDD Kaydedici (`pdd-recorder`)

**Ölçüt:** Projeyi hiç bilmeyen biri, yalnız `docs/` klasörünü ve `docs/prompts/RUNBOOK.md` sırasını kullanarak herhangi bir yapay zekâya (ChatGPT, Claude, Gemini, Codex vb.) aynı tabloları, API'yi, rolleri, ekranları ve iş kurallarını kurdurabilmelidir. Kodun satır satır aynı olması beklenmez; davranış ve sözleşmeler aynı olmalıdır.

## Neyin yeri neresi

| Bilgi | Dosya |
|---|---|
| Konu, kullanıcılar, kapsam | `docs/01-project-overview.md` |
| Numaralı gereksinimler (FR-01 …) | `docs/02-functional-requirements.md` |
| Teknoloji ve sürümler, klasör düzeni, kodlama kuralları, ortak API ve hata biçimi, ortam değişkenleri, yayınlama | `docs/03-technical-architecture.md` |
| Tablolar, alanlar, ilişkiler, kısıtlar | `docs/04-database-design.md` |
| Ekran listesi, navigasyon, görsel kurallar | `docs/05-ui-ux-guidelines.md` |
| Oturum, roller, yetki tablosu | `docs/06-authentication-authorization.md` |
| Yapay zekâya verilecek adım | `docs/prompts/NN-<konu>.md` |
| Prompt şablonu | `docs/prompts/TEMPLATE.md` |
| Prompt'ların sırası, kapsamı ve durumu | `docs/prompts/RUNBOOK.md` |

Bir kural tek yerde yazılır. Prompt, ortak bilgiyi kopyalamaz; hangi dosyanın hangi bölümünün okunacağını söyler. Kararın geçmişi ve gerekçesi `docs/`'a değil `wiki/`'ye aittir.

## Adım 1: Gerçek durumu topla

1. **Sohbet:** Bu oturumdaki kararlar, istekler ve düzeltmeler.
2. **İşlenmemiş kararlar:** `grep -rl "^yetkili_kaynak: yok" wiki/decisions/`. Bu modülü ilgilendiren ve `durum: aktif` olanları alın. `karar_veren: oneri` olanları almayın.
3. **Kod:** `git status --short` ile yeni dosyaları da görün.
   - Prompt dosyası zaten varsa: `git log -1 --format=%h -- docs/prompts/NN-<konu>.md` ile son sürümünü bulun, `git diff <sürüm> -- mobile backend` ile o günden beri değişeni okuyun.
   - Depoda hiç commit yoksa `git diff` boş döner; modülün dosyalarını doğrudan okuyun.
   - Sohbette geçmeyen paketleri, doğrulamaları, ortam değişkenlerini ve hata çözümlerini özellikle arayın.
4. **Mevcut dokümanlar:** `docs/` içindeki ilgili dosyalar ve prompt numaraları.

Kod ile `docs/` farklıysa hangisinin doğru olduğunu tahmin etmeyin. Sohbette kullanıcının kararı varsa onu esas alın; yoksa farkı gösterip sorun.

Modül henüz kodlanmadıysa yine uygulanabilir: 3. maddeyi atlayın, prompt'u dokümanlardan taslak olarak yazın ve kod bitince yeniden eşitleyin.

## Adım 2: Ortak dokümanları güncelle

Modülün iş kurallarını ve birden çok modülü etkileyen bilgiyi (sürüm, tablo, ortak API biçimi, rol yetkisi) yukarıdaki tabloya göre `docs/01`–`06` dosyalarına işleyin. Eski bilginin yerine yazın; altına ek veya düzeltme notu bırakmayın.

## Adım 3: Prompt'u yaz

- **Yeni konu:** numarası, dosya adı ve kapsamı RUNBOOK'taki sıra tablosundan alınır. Konu tabloda yoksa önce kullanıcıya sorup tabloya ekleyin.
- **Mevcut konunun değişmesi:** aynı dosyayı baştan yazılmış gibi yeniden düzenleyin; sonuna yama eklemeyin.
- Bir prompt tek oturumda uygulanıp test edilebilecek büyüklükte olur; büyükse bölün.

Yazım kuralları:

- **İlk ve tek şartname gibi yazın.** "Önce X yaptık, sonra Y'ye çevirdik" gibi geçmiş anlatımı olmaz.
- **Kesin yazın.** Kütüphane ve sürüm, dosya yolu, alan adı ve tipi, HTTP durum kodu, hata metni. "Uygun bir kütüphane seç", "gerekli kontrolleri ekle" gibi ifadeler kullanılmaz.
- **Sürümleri koddan alın** (`pubspec.yaml`, `pom.xml`); ezberden yazmayın.
- **Araçtan bağımsız yazın.** Slash komutu, skill adı, IDE kısayolu veya belirli bir agent'a özel komut olmaz.
- **Kaynak kod yapıştırmayın;** sözleşmeyi yazın (klasör ağacı, tablo, JSON örneği, iş kuralı). Yalnız birebir aynı olması gereken kısa parça (ör. yapılandırma satırı) alınır.
- **Gizli değer yazmayın;** ortam değişkeninin adını ve nasıl elde edileceğini yazın.

Prompt, [`docs/prompts/TEMPLATE.md`](../../../docs/prompts/TEMPLATE.md) şablonuyla yazılır. Bölümlerin adını ve sırasını değiştirmeyin; şablon değişecekse o dosyada değiştirin.

## Adım 4: `docs/prompts/RUNBOOK.md`

Projeyi sıfırdan kuracak kişinin tek rehberidir. Şu bölümleri güncel tutun:

1. **Gerekenler:** kurulacak araçlar ve sürümleri, açılacak hesaplar, doldurulacak ortam değişkenleri.
2. **Başlangıç mesajı:** yapay zekâya kopyalanıp verilecek ilk mesaj. Örnek:
   > Bu klasördeki `docs/01`–`06` dosyalarını oku. RUNBOOK'un başındaki backend sorusunu bana sor. Sonra `docs/prompts/` altındaki dosyaları cevabıma göre, RUNBOOK tablosundaki sırayla, her seferinde yalnız birini uygula. Her adımın sonunda kabul kriterlerini çalıştır; hepsi geçmeden sonraki adıma geçme. Dokümanda yazmayan bir karar gerekirse varsayım yapma, bana sor.
3. **Sıra tablosu:** `No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum`. Eşitlenen prompt'un satırını koda göre düzeltin; kabul kriterleri geçtiyse durumunu "Uygulandı" yapın. Altındaki "Birden çok prompt'a bölünen işler" tablosunu da güncel tutun.
4. **Son kontrol:** sistemin bütününü doğrulayan birkaç uçtan uca senaryo, her rol için en az bir tane.

Depo kökünde `README.md` varsa RUNBOOK'a bağlantı verdiğini kontrol edin; yoksa oluşturmayı kullanıcıya önerin.

## Adım 5: Yabancı gözüyle kontrol

Sohbeti yok sayıp yalnız `docs/` içinden prompt'u baştan okuyun:

- [ ] Adı geçen her dosya, tablo, rol ve FR numarası `docs/` içinde var mı?
- [ ] Uygulayan yapay zekânın tahmin etmesi gereken bir şey kaldı mı?
- [ ] Koddaki her paket, ortam değişkeni ve iş kuralı bir dokümanda geçiyor mu?
- [ ] `wiki/` bağlantısı, sohbet izi veya gizli değer kaldı mı?
- [ ] Kabul kriterleri gerçekten çalıştırılabilir mi? Bu oturumda çalıştırılmadıysa raporda belirtin.

Sonra `docs/`'a işlenen wiki kararlarında yalnız `yetkili_kaynak` alanını ilgili `docs/` yoluyla, `guncelleme` alanını bugünün tarihiyle güncelleyin. Başka wiki içeriği yazmayın.

## Adım 6: Kısa rapor

1. Oluşturulan ve güncellenen dosyalar.
2. Sohbette geçmeyip koddan yakalanan ayrıntılar.
3. Başka bir yapay zekâda farklı sonuç çıkarabilecek, hâlâ belirsiz noktalar.
4. Oturumda kaydedilmemiş karar varsa `wiki-ingest` önerisi.

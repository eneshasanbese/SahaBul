---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [pdd, calisma-duzeni, mobil]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
  - wiki/raw/sessions/cade9c1d-c0db-4df9-9ae8-5a7c838e5243.2026-12-30.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-4.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
tarih: 2026-12-28
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# Kod aşaması uzak backend ile, mobil ve backend ayrı yürür

> Mobil uygulama uzak backend'e bağlanır; canlıda ve telefonda denenmeyen prompt "Uygulandı" sayılmaz.

## Karar
Prompt'ların sırası [RUNBOOK.md](../../docs/prompts/RUNBOOK.md) dosyasındadır. RUNBOOK'taki backend sorusunun cevabı: uzak backend.

- **İş bölümü:** Mobil uygulama bir oturumda, backend ayrı bir projede başka bir agent'la yazılır. Mobili yazan agent `backend/` klasörüne yazmaz, backend prompt'larını yalnız API bilgisi için okur.
- **Hız:** Her seferinde tek prompt uygulanır. Agent sonucu ve denenmeyenleri yazar, sonra durur.
- **Sahte veri:** Yalnız testlerde kullanılır, uygulamaya konmaz.
- **"Uygulandı" şartı:** API kullanan prompt canlıda denenmeden, telefon isteyen kriter telefonda geçmeden durum değişmez. Bu, sıradaki prompt'a geçmeyi engellemez.
- **Telefon denemeleri** sona bırakıldı (2026-12-30); adımları [[acik-kararlar]] sayfasındadır. Kullanıcı 35'i başlatırken, agent kod yazarken denemeleri kendisi yapacağını söyledi (2026-12-31).
- **Telefon listesi:** Her prompt'un telefon adımları ve denenmeyenleri o sayfada kendi başlığının altına yazılır (2026-12-30).
- **Testler:** Aynı anda iki `flutter test` başlatılmaz (2026-12-30). İkisi aynı önbellek klasörünü kullanınca çakıştı, testler takılı kaldı.
- **Commit:** Kullanıcı yapar. Agent komutları prompt numarasına göre böler; her komut dosyaları ve mesajı birlikte taşır, doğrudan yapıştırılır.
- **Rapor:** İş bitince agent kendi kararlarını, güncellediği dokümanları, güncellenmesi gerekenleri, denenmeyenleri ve kullanıcının yapacaklarını beş başlıkta yazar.
- **Eksik API bilgisi:** Agent tahmin etmez, sorar.
- **Deneme kodu:** Prompt aşamasında geçici klasörde yazılan kod örnek alınır, olduğu gibi kopyalanmaz.
- **Ortak klasör:** İki agent aynı dokümanları değiştirebilir. Agent başkasının değişikliğini geri almaz, RUNBOOK'ta yalnız kendi satırını değiştirir.

## Bağlam
Prompt aşaması 2026-12-28'de bitti. Kullanıcı kod aşamasını bu kuralları tek mesajda vererek başlattı; telefon kriterlerini 05'ten önce ekledi.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **Backend'i bu depoda kurmak:** RUNBOOK'taki diğer cevaptı, seçilmedi.

## Sonuçlar
- 00, 04, 05 ve 07 bu düzenle bitti: [[2026-12-29-mobil-temel-ve-hesap-oturumu]].
- 13–16 ve 20–22'nin kodu yazıldı: [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]].
- 23, 25, 28, 29, 31, 34, 35, 37 ve 38'in kodu yazıldı: [[2026-12-29-mobil-temel-ve-hesap-oturumu]].
- 39 da bitti: 2027-01-01'de bütün mobil prompt'lar telefonda ve emülatörde denenip "Uygulandı" oldu. Durum sütunu ertesi gün kaldırıldı: [[2027-01-02-runbook-durum-tutmaz]].
- Telefon kriterinin nasıl kontrol edileceği ders oldu: [[sonuc-kontrol-edilmeden-dogru-sayilmaz]].

## Bağlantılar
- [[2026-12-26-once-promptlar-sonra-kod]] — kod aşamasını sona bırakan karar
- [[2026-12-26-prompt-sirasi]] — uygulanan sıra
- [[2027-01-02-runbook-durum-tutmaz]] — aşama bitince kalkan durum bilgisi
- [[2026-12-28-selenium-testleri-ayri-projede]] — backend'in de yazıldığı ayrı proje
- [[2026-12-28-tek-backend-sahabul-web-deposunda]] — iki deponun iş bölümü
- [[sahabul-web]] — backend'in, web'in ve testlerin kararları
- [[2026-12-29-mobil-altyapi-ve-form-ayrintilari]] — bu aşamada çıkan ayrıntılar
- [[sonuc-kontrol-edilmeden-dogru-sayilmaz]] — telefon denemesinin kontrolü
- [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]] — düzenin sürdüğü oturum
- [[2026-12-29-uygulama-ek-ayarsiz-canli-adrese-baglanir]] — uygulamanın uzak backend'e bağlanma yolu
- [[2026-12-29-mobil-temel-ve-hesap-oturumu]] — düzenin başladığı ve sürdüğü oturum

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-28 23:11 — kullanıcının başlangıç mesajı
- Aynı oturum, 2026-12-29 02:11 — telefon kriterleri geçmeden "Uygulandı" yapılmaması
- Oturum `cade9c1d-c0db-4df9-9ae8-5a7c838e5243`, 2026-12-30 13:58 — raporun beş başlığı
- Aynı oturum, 2026-12-30 14:21 — commit komutlarının biçimi
- Aynı oturum, 2026-12-30 14:21, 16:05 ve 16:47 — telefon denemesinin sona kalması
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-30 19:56 ve 21:15 — telefon adımlarının ve denenmeyenlerin prompt prompt yazılması
- Aynı oturum, 2026-12-30 20:51 — iki test koşusunun aynı anda başlatılmaması
- Aynı oturum, 2026-12-31 19:00 — telefon denemelerinin kod yazılırken yapılması
- Aynı oturum, 2027-01-01 19:46 – 19:51 — son görünüm kontrolü ve 39'un bitmesi

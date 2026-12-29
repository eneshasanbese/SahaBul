---
tur: karar
durum: aktif
guncelleme: 2026-12-29
tags: [pdd, calisma-duzeni, mobil]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
tarih: 2026-12-28
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# Kod aşaması uzak backend ile, mobil ve backend ayrı yürür

> Mobil uygulama uzak backend'e bağlanır; canlıda ve telefonda denenmeyen prompt "Uygulandı" sayılmaz.

## Karar
Prompt'ların sırası ve durumu [RUNBOOK.md](../../docs/prompts/RUNBOOK.md) dosyasındadır. RUNBOOK'taki backend sorusunun cevabı: uzak backend.

- **İş bölümü:** Mobil uygulama bir oturumda, backend ayrı bir projede başka bir agent'la yazılır. Mobili yazan agent `backend/` klasörüne yazmaz, backend prompt'larını yalnız API bilgisi için okur.
- **Hız:** Her seferinde tek prompt uygulanır. Agent sonucu ve denenmeyenleri yazar, sonra durur.
- **Sahte veri:** Yalnız testlerde kullanılır, uygulamaya konmaz.
- **"Uygulandı" şartı:** API kullanan prompt canlıda denenmeden, telefon isteyen kriter telefonda geçmeden durum değişmez. Bu, sıradaki prompt'a geçmeyi engellemez.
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
- Telefon kriterinin nasıl kontrol edileceği ders oldu: [[sonuc-kontrol-edilmeden-dogru-sayilmaz]].

## Bağlantılar
- [[2026-12-26-once-promptlar-sonra-kod]] — kod aşamasını sona bırakan karar
- [[2026-12-26-prompt-sirasi]] — uygulanan sıra
- [[2026-12-28-selenium-testleri-ayri-projede]] — backend'in de yazıldığı ayrı proje
- [[2026-12-29-mobil-altyapi-ve-form-ayrintilari]] — bu aşamada çıkan ayrıntılar
- [[sonuc-kontrol-edilmeden-dogru-sayilmaz]] — telefon denemesinin kontrolü

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-28 23:11 — kullanıcının başlangıç mesajı
- Aynı oturum, 2026-12-29 02:11 — telefon kriterleri geçmeden "Uygulandı" yapılmaması

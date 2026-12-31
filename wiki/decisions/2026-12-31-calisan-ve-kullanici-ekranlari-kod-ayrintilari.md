---
tur: karar
durum: aktif
guncelleme: 2026-12-31
tags: [calisan, kullanici, mobil]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
tarih: 2026-12-31
karar_veren: kullanici
yetkili_kaynak: docs/prompts/31-employee-screens.md
---

# Çalışan ve kullanıcı ekranlarının kod yazılırken netleşen ayrıntıları

> E-postada harf ve boşluk farkı sayılmaz, yeni kod gönderilirken davet iptal edilemez, boş liste yazısı aramayla birlikte değişir.

## Karar
Ayrıntı [31](../../docs/prompts/31-employee-screens.md) ve [34](../../docs/prompts/34-user-management-screen.md) numaralı prompt'lardadır.

**Davet ve çalışanlar (31)**
- E-postalar karşılaştırılırken büyük-küçük harf ve kenar boşluğu farkı her yerde aynı kuralla yok sayılır.
- Kişiye yeni kod gönderilirken penceresindeki "Daveti iptal et" seçilemez.
- Davet formunun durumu ve kişi satırları, 28'deki ilan formu gibi ayrı dosyalardadır.

**Kullanıcılar (34)**
- Boş liste yazısı listeyi kendisi dinler; sonuçsuz aramada "Kullanıcı bulunamadı" yazar.
- Pencerelerin testleri ayrı dosyadadır. İşletmeler'in testi yalnız kendi ekranını açar.

## Bağlam
Kararları agent kod yazarken verdi ve her prompt'un sonunda bildirdi. Kullanıcı hepsini 31 Aralık'ta özet olarak görüp onayladı.

## Gerekçe
- Testte, boş listeden sonuçsuz aramaya geçince eski yazı ("Henüz kullanıcı yok") ekranda kalıyordu.
- Kullanıcılar gerçek ekran olunca, onu komşu ekran olarak açan İşletmeler testi beklenmeyen istek yüzünden düştü.
- 31'in kararları için raporda ayrıca gerekçe yazılmadı.

## Vazgeçilen seçenekler
- **İşletmeler ekranındaki boş yazıyı da değiştirmek:** Orada da aynı yapı var. Sorun yalnız cevap anında gelirse çıkabildiği için dokunulmadı.

## Sonuçlar
- 31 ve 34 numaralı prompt'lar kodla eşitlendi.
- İkisi de canlıda hesapla ve telefonda denenmedi: [[acik-kararlar]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-27-davet-ve-calisan-ayrintilari]] — 31'in prompt yazılırken verilen kararları
- [[2026-12-27-kullanici-ve-sikayet-ayrintilari]] — 34'ün prompt yazılırken verilen kararları
- [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]] — aynı oturumun önceki ekranları
- [[2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari]] — aynı oturumun sonraki ekranları
- [[acik-kararlar]] — telefonda denenecekler

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-31 00:21 — 31'in kararları
- Aynı oturum, 2026-12-31 00:53 — 34'ün kararları
- Aynı oturum, 2026-12-31 — özetin onayı

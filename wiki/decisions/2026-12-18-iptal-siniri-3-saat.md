---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [rezervasyon, odeme]
kaynak:
  - wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.2026-12-18.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/01-project-overview.md
---

# Oyuncu için iptal sınırı 3 saattir

> Maça 3 saat kalana kadar iptal eden oyuncu parasının tamamını alır; sonrasında iptal ve iade yoktur.

## Karar
Bütün işletmelerde tek bir iptal sınırı uygulanır. Kuralın güncel hâli: [proje tanımı](../../docs/01-project-overview.md), 4. bölüm.

## Bağlam
Agent 6 saat önerdi, kullanıcı 3 saati uygun buldu.

## Gerekçe
- Tek cümleyle anlatılır ve oyuncu her sahada aynı kuralla karşılaşır.
- İşletmeye saati yeniden satması için zaman bırakır.

## Vazgeçilen seçenekler
- **Kademeli iade:** Anlatması ve test etmesi daha zor.
- **Süreyi işletmenin belirlemesi:** Oyuncu her sahada farklı kuralla karşılaşırdı.
- **"Gelmedi" kaydı ve rezervasyon yasağı:** Tesiste ödeme düşünülürken önerildi. Ücret önceden alınınca gereksiz kaldı.

## Sonuçlar
- İşletme iptal ederse ücretin tamamı iade edilir.

## Bağlantılar
- [[2026-12-19-kendi-test-odeme-modulumuz]] — iadenin dayandığı ödeme kararı
- [[2026-12-18-yorum-kurallari]] — "gelmedi" işareti orada da reddedildi
- [[2026-12-18-son-dakika-satisi]] — sınırdan sonra yapılan rezervasyonlar
- [[2026-12-19-yonetici-rezervasyon-iptali]] — yöneticinin iptali
- [[2026-12-27-suren-mac-yazisi]] — süren maçta görünen not

## Kaynaklar
- Oturum `aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de`, 2026-12-18 14:26 ve 14:30 — seçenekler
- Aynı oturum, 14:33 — tek sınır ve 3 saat

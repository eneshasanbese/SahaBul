---
tur: karar
durum: arsiv
guncelleme: 2026-12-19
tags: [odeme, backend]
kaynak:
  - wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.2026-12-18.jsonl
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/01-project-overview.md
---

# Ödeme uygulamadan, iyzico test ortamıyla yapılır

> Oyuncu ücreti uygulamadan kartla öder; iyzico'nun test ortamı kullanıldığı için gerçek para çekilmez.

**Arşiv (2026-12-19):** Ödeme uygulamadan alınmaya devam ediyor, ama iyzico kullanılmıyor. Yerine geçen: [[2026-12-19-kendi-test-odeme-modulumuz]].

## Karar
Ödeme uygulama içinden alınır ve iyzico sandbox ile çalışır. Kuralların güncel hâli: [proje tanımı](../../docs/01-project-overview.md), 4. ve 5. bölüm.

## Bağlam
Kullanıcı önce tesiste ödemeyi seçti (14:25). Sonraki soruda fikrini değiştirip uygulamadan ödeme istedi ve bunun mock veya ücretsiz bir altyapıyla yapılıp yapılamayacağını sordu (14:30).

## Gerekçe
- Sandbox'ta backend gerçek bir dış servisle konuşur; mock veri kabul etmeyen ders şartına uygundur.
- Test kartlarıyla başarılı ve başarısız ödeme denenebilir, iade desteklenir.

## Vazgeçilen seçenekler
- **Tesiste ödeme:** Önce seçildi, sonra kullanıcı uygulamadan ödemeyi tercih etti.
- **Havale ile kapora:** Dekont onayı beklemek anında kesinleşmeyi bozardı.
- **Stripe:** Türkiye, incelenen üçüncü taraf kaynaklara göre desteklenen ülkeler arasında değil; Stripe'ın kendi listesinden doğrulanmadı.

## Sonuçlar
- Saat, ödeme sürerken geçici olarak ayrılır.
- Ödeme önceden alındığı için iptal kuralı iadeye dönüştü ve "gelmedi" cezası önerisi geri çekildi.
- Kullanıcı sandbox hesabını açtı ve panele girebiliyor. Anahtarlar henüz denenmedi: [[acik-kararlar]].

## Bağlantılar
- [[2026-12-19-kendi-test-odeme-modulumuz]] — yerine geçen karar
- [[2026-12-18-odeme-ekranini-kendimiz-yaziyoruz]] — kart formunun kimde olduğu
- [[2026-12-18-iptal-siniri-3-saat]] — iade kuralı
- [[2026-12-18-takvim-ve-aninda-rezervasyon]] — kesinleşme akışı
- [[2026-12-18-odeme-suresi-5-dakika]] — saatin ne kadar ayrıldığı
- [[acik-kararlar]] — anahtarların denenmesi

## Kaynaklar
- Oturum `aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de`, 2026-12-18 14:25 — tesiste ödeme seçimi
- Aynı oturum, 14:30 — uygulamadan ödemeye geçiş ve web araştırması
- Aynı oturum, 14:50 — proje tanımının onayı
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:08 — hesabın açılması
- [iyzico test kartları](https://docs.iyzico.com/ek-bilgiler/test-kartlari), [canlı ve test ortamı](https://docs.iyzico.com/en/getting-started/preliminaries/live-vs-sandbox), [iade](https://docs.iyzico.com/v/en/advanced/refund-and-cancel)

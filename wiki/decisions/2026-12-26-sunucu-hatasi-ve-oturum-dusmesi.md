---
tur: karar
durum: aktif
guncelleme: 2026-12-29
tags: [arayuz, mobil, oturum]
kaynak:
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-2.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Sunucu hatası, zaman aşımı ve oturum düşmesi

> Cevap 3 dakika beklenir; gelmezse sunucu hatası yazar. Oturum düşünce Giriş ekranı açılır, nedeni söylenmez.

## Karar
Görünüm ve yazılar [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 4. bölümünde, bekleme süresi [mimarinin](../../docs/03-technical-architecture.md) "Mobil istekler" başlığında.

- **Sunucu hatası** bağlantı hatasıyla aynı düzende, "Bir sorun oluştu" yazısıyla görünür.
- **Zaman aşımı** 3 dakikadır; süre dolunca sunucu hatası yazıları çıkar.
- **Oturum düşmesi:** Giriş ekranı açılır, "Oturumun kapandı. Yeniden giriş yap." yazar, nedeni yazmaz.
- **Uyuyan sunucu** için ayrı bir yazı yoktur.

## Bağlam
Bağlantı hatasının görünümü 2. parçada yazılmıştı; sunucu hatası, zaman aşımı ve oturum düşmesi açık kalmıştı. Agent önerdi; kullanıcı süreyi değiştirdi, uyanma yazısını istemedi, kalanı kabul etti.

## Gerekçe
- Render'ın ücretsiz planında uyuyan backend'in açılması yaklaşık bir dakika sürer; kısa süre ilk açılışta hep hata verirdi. Kullanıcı 3 dakikayı seçerken ayrıca gerekçe belirtmedi.
- Hesabı askıda olan kişi nedeni giriş yapmayı deneyince görür.

## Vazgeçilen seçenekler
- **90 saniye bekleme:** Agent'ın önerisiydi; kullanıcı "3 dakika olsun" dedi.
- **Açılışta "Sunucu uyanıyor, bu bir dakika sürebilir." yazısı:** Kullanıcı gerek görmedi.

## Sonuçlar
Agent dokümana yazarken üç ayrıntı ekledi ve kullanıcıya bildirdi:
- Uygulama açılırken oturum sorulamazsa aynı hata görünümü açılışta çıkar.
- Ödeme isteğinde sunucu hatası da bağlantı kopması gibi işlenir, sonuç sorulur (FR-38).
- Oturum düşünce önceki ekranlara geri dönülmez.

Canlı denemede uyuyan backend 54 saniye sonra bekleme sayfası değil, normal JSON cevabı verdi; 3 dakikalık bekleme yetti.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan hata yazıları ve uyanma cevabı soruları
- [[2026-12-24-baglanti-hatasi-ve-secim-pencereleri]] — aynı düzeni kullanan bağlantı hatası
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — uyuyan backend'in nedeni
- [[2026-12-19-veritabaninda-oturum-kaydi]] — oturumun hemen kapanabilmesi
- [[2026-12-26-hesap-ve-oturum-ayrintilari]] — girişsiz sayfada oturumun kapanması
- [[2026-12-26-teknik-altyapi-ayrintilari]] — 15 saniyelik bağlantı süresi
- [[2026-12-29-mobil-altyapi-ve-form-ayrintilari]] — oturum düşünce hata şeridinin çıkmaması

## Kaynaklar
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-26 00:15 — hata durumları önerisi
- Aynı oturum, 2026-12-26 11:12 — kullanıcının cevabı: 3 dakika, uyanma yazısı yok, oturum düşmesi kabul
- [Render SSS](https://render.com/docs/faq), 2026-12-26'da bakıldı — uyanmanın yaklaşık bir dakika sürmesi
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-29 10:20 — uyuyan backend'in cevabı

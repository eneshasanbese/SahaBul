---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [bildirim, mobil, backend]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Firebase yalnız telefon bildirimi için kullanılır

> Bildirimler uygulamada kayıtlı durur ve Firebase'in mesaj servisiyle (FCM) telefona da gönderilir; başka hiçbir iş Firebase'e bağlanmaz.

## Karar
Her bildirim uygulama içinde saklanır ve telefona da gider. Veritabanı, giriş ve backend Spring Boot'ta kalır. Bildirim kuralları: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-56 – FR-58.

## Bağlam
Kullanıcı iki bildirim türünü de istedi ama Firebase'siz yapılıp yapılamayacağını sordu. Seçenekler karşılaştırılınca Firebase'i yalnız bildirim için kabul etti.

## Gerekçe
- Agent'a göre uygulama kapalıyken Android'de anında bildirimin standart yolu FCM'dir; OneSignal gibi servisler de Android'de onu kullanır. Bu bilgi oturumda kaynaktan doğrulanmadı.
- Oyuncu, işletmenin iptalini uygulamayı açmadan öğrenir.

## Vazgeçilen seçenekler
- **Arka planda yaklaşık 15 dakikada bir kontrol:** Android bunu geciktirebilir; maça 30 dakika kala gelen istek geç görülürdü.
- **Yalnız uygulama içi:** Oyuncu iptalden habersiz sahaya gidebilirdi.
- **Uygulama içi ve e-posta:** Acil konular için yavaş kalırdı.

## Sonuçlar
- Firebase projesi açılır; backend'in gizli anahtarı depoya yazılmaz.
- FCM kullanımı [teknik mimarinin](../../docs/03-technical-architecture.md) 10. bölümündedir.

## Bağlantılar
- [[2026-12-19-backend-mvc-klasor-yapisi]] — bildirimlerin olaylarla yazılması
- [[2026-12-18-backend-spring-boot]] — Firebase'in backend olarak seçilmediği karar
- [[2026-12-18-oyuncu-ilani-kurallari]] — bildirimlerin en acil olduğu özellik

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:38 — kullanıcının Firebase'siz yolu sorması
- Aynı oturum, 15:39 — Firebase'in yalnız bildirim için seçilmesi

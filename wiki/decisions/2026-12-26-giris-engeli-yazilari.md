---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [arayuz, hesap, backend]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Girişi engellenen kişi nedenini görür

> Dört engelin ayrı yazısı var; giriş kilitliyken parolaya bakılmaz ve her denemede kilit yazısı çıkar.

## Karar
Yazılar [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 1'de, kilit kuralı [FR-07](../../docs/02-functional-requirements.md)'dedir.

- **Ayrı yazısı olan durumlar:** giriş kilitli, kayıt tamamlanmamış, hesap pasif, hesap askıda.
- **Kilit:** Doğru parolayla da girilemez; her denemede kilit yazısı çıkar.
- **Diğer üçü** yalnız parola doğruysa görünür.

## Bağlam
Doküman nedenin yazılacağını söylüyor, yazıları vermiyordu. Agent dört yazıyı önerdi, kullanıcı kabul etti. Kabul edilen hâlde kilit yazısı da yalnız doğru parolada çıkıyordu; agent sonra bunda açık bulup yeniden sordu.

## Gerekçe
Kilit yazısı yalnız doğru parolada çıksaydı, kilit süresince denemeye devam eden biri yazıyı görünce parolayı bulduğunu anlar ve 15 dakika sonra girerdi.

## Vazgeçilen seçenekler
- **Kilit yazısının yalnız doğru parolada çıkması:** Kilit, parola tahminini durdurmazdı.
- **Kilitliyken hep "E-posta veya parola yanlış.":** Hesabın sahibi neden giremediğini anlamazdı.

## Sonuçlar
5 yanlış denemeden sonra o e-postanın kayıtlı olduğu anlaşılır. Bunu kayıt ekranı zaten söylüyor.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan soru
- [[2026-12-24-hesap-ekranlari-kurallari]] — giriş hatasının görünümü
- [[2026-12-23-tamamlanmamis-kayit]] — tamamlanmamış kaydın anlamı
- [[2026-12-26-hesap-ve-oturum-ayrintilari]] — aynı ekranların diğer kuralları

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 13:43 — yazıların önerilmesi
- Aynı oturum, 2026-12-26 13:45 — "yazıları ekle"
- Aynı oturum, 2026-12-26 13:46 ve 13:54 — kilit sorusu ve "Hep kilit yazısı" cevabı

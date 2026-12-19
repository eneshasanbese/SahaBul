---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [mobil]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Flutter'da Provider kullanılır, backend çağrıları repository'de durur

> Durum yönetimi Provider + ChangeNotifier ile yapılır; ekranlar backend'i doğrudan çağırmaz.

## Karar
Durum sınıfları Provider + ChangeNotifier ile yazılır. Backend çağrıları `repositories/` katmanından geçer. Güncel hâli: [teknik mimari](../../docs/03-technical-architecture.md), 3. ve 4. bölüm.

## Bağlam
Çağrıların nasıl düzenleneceği backend seçiminden beri açıktı. Agent katmanları öneri olarak, durum yönetimini üç seçenekle sundu. Kullanıcı Provider'ı seçti, nedenini söylemedi.

## Gerekçe
Agent'ın önerisindeki nedenler:
- Öğrenmesi ve derste anlatması en kolay olandır.
- Çağrılar tek katmanda durunca adres veya backend değişikliği ekranlara dokunmaz.

## Vazgeçilen seçenekler
- **Riverpod:** Yükleniyor ve hata durumları hazır gelir, ama öğrenilecek kavram daha çoktur.
- **Bloc:** Aynı iş için en çok dosya ve kod ister.

## Sonuçlar
- Yükleniyor, hata, boş ve veri durumları için ortak bir sınıf yazılır.

## Bağlantılar
- [[2026-12-18-backend-spring-boot]] — çağrılan backend ve Supabase yedeği

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-19 10:27 — katman önerisi ve seçenekler
- Aynı oturum, 10:34 — kullanıcının seçimi

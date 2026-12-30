---
tur: karar
durum: aktif
guncelleme: 2026-12-31
tags: [mobil, yayinlama]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
tarih: 2026-12-29
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Uygulama ek ayar olmadan canlı backend'e bağlanır

> Backend adresinin varsayılanı canlı adrestir; derlerken başka adres verilirse o geçerlidir.

## Karar
Uygulama düz `flutter run` ile veya editörün Run düğmesiyle açılır ve canlı backend'e bağlanır. `--dart-define` ile verilen `API_BASE_URL` varsayılanın önüne geçer. Kendi backend'ini kuran kişi varsayılan adresi kendi yayın adresiyle değiştirir.

Kural [mimaride](../../docs/03-technical-architecture.md), adres [RUNBOOK'tadır](../../docs/prompts/RUNBOOK.md).

## Bağlam
Adres verilmeden çalıştırılan uygulama açılış ekranında takılıyordu. Bunu kullanıcı fark etti.

## Gerekçe
Projeyi prompt'lardan kuran herkeste, her editörde ek ayar olmadan açılmalı.

## Vazgeçilen seçenekler
- **Adresi her çalıştırmada vermek:** Önceki kural buydu; adres verilmeyince uygulama başlamıyordu.

## Sonuçlar
- 04 ve 39 numaralı prompt'lar, mimari ve RUNBOOK düzeltildi; APK da ek ayarsız derlenir.
- Telefonda düz `flutter run` ile denendi, Giriş ekranı açıldı.
- Canlı adres değişirse RUNBOOK ve koddaki varsayılan birlikte değiştirilir.

## Bağlantılar
- [[2026-12-28-kod-asamasi-duzeni]] — uzak backend seçimi
- [[2026-12-26-teknik-altyapi-ayrintilari]] — mobil altyapının önceki kararları
- [[2026-12-27-teslim-ve-uctan-uca-deneme]] — aynı adrese bağlanan APK

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-29 23:26 — kullanıcının isteği ve gerekçesi
- Aynı oturum, 2026-12-29 23:32 — düzeltme ve telefondaki deneme

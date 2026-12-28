---
tur: ders
durum: tamamlandi
guncelleme: 2026-12-28
tags: [test, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
---

# Başarılı görünen sonuç kontrol edilmeden doğru sayılmaz

> Betiğin "oldu" demesi yetmez; çıktının yeni olduğu ve nedeninin doğru olduğu ayrıca kontrol edilir.

## Belirti
- 39 denenirken agent "APK derlendi" dedi, oysa derleme başarısız olmuştu. Bakılan dosya önceki denemeden kalmıştı. Agent bunu aynı dakika içinde fark edip düzeltti.
- 1A ve 2A denenirken bozulan on kuralın hepsi "yakalandı" göründü ama düşen testlerin adı boştu. Testlerin doğru nedenle düştüğü belli değildi.

## Kök neden
- Derleme betiği, derleme başarısız olsa da klasördeki eski APK'yı kopyalıyordu.
- Kural bozma betiği yalnız koşunun başarısız bittiğine bakıyordu; test başka bir nedenle düşse de "yakalandı" yazardı.

## Çözüm
- Betik önce eski APK'yı siliyor. Aynı uyarı [39 numaralı prompt'a](../../docs/prompts/39-release.md) yazıldı.
- Betik düşen testin adını yazıyor ve bozulmamış kodu da koşuyor. İkinci koşuda bozulmamış kod geçti, bozulan her kuralda beklenen test düştü.

## Önlem
- Çıktı üreten betik işe eski çıktıyı silerek başlar.
- Kural bozarken bozulmamış kod da aynı yoldan koşulur ve düşen testin adına bakılır.
- Sonuç kullanıcıya bu kontrolden sonra bildirilir.

## Bağlantılar
- [[prompt-yazarken-gecici-projede-denenir]] — kural bozma yönteminin dersi

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 23:47 — eski APK ve düzeltme
- Aynı oturum, 2026-12-28 21:30 – 21:43 — kontrol koşusu

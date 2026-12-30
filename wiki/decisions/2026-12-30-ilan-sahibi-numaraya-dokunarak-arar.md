---
tur: karar
durum: aktif
guncelleme: 2026-12-31
tags: [ilan, arayuz, mobil]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
tarih: 2026-12-30
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# İlan sahibi, "Katılanlar"da numaraya dokunarak arar

> Kabul edilen oyuncunun numarası bağlantı rengindedir; dokununca telefonun arama uygulaması açılır.

## Karar
İlan sahibinin gördüğü "Katılanlar" listesinde numara dokunulabilir. Sağdaki simge, oyuncuyu çıkarma simgesi olarak kalır. Katılan oyuncunun ekranı değişmedi; orada telefon simgesi vardır.

Kural [docs/05'te](../../docs/05-ui-ux-guidelines.md) Ekran 14'tedir, uygulaması [29 numaralı prompt'tadır](../../docs/prompts/29-ad-detail-screen.md).

## Bağlam
29 yazılırken iki doküman çelişti. Prompt 29, numaranın iki tarafta da arama uygulamasını açmasını istiyordu. docs/05 ise ilan sahibinin listesinde numarayı yalnız yazı olarak gösteriyordu; sağdaki tek simge de çıkarma simgesiydi. Agent üç seçenekle sordu, önerdiği seçeneği kullanıcı seçti.

## Gerekçe
Kullanıcı ayrıca gerekçe yazmadı. Seçenek şu nedenlerle önerilmişti:
- İlan sahibi, kabul ettiği oyuncuyu ekrandan arayabilir.
- Satıra yeni simge eklenmez; çıkarma simgesi yerinde kalır, ada ayrılan yer daralmaz.

## Vazgeçilen seçenekler
- **Çıkarma simgesinin soluna telefon simgesi eklemek:** İki ekran aynı görünürdü ama dar ekranda ada daha az yer kalırdı.
- **Numarayı yalnız yazı olarak bırakmak:** docs/05 değişmezdi ama ilan sahibi numaraya dokunarak arayamazdı; prompt 29'daki "iki tarafta da" ifadesi de düzeltilirdi.

## Sonuçlar
- docs/05'e dokunulabilir numara kuralı eklendi, çelişki kapandı.
- Arama, Rezervasyon ayrıntısındaki aramayla aynı işlevi kullanır: [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]].
- Telefonda denenmedi: [[acik-kararlar]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-20-kabul-edilen-oyuncuyu-cikarma]] — aynı satırdaki çıkarma simgesinin kuralı
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — ilan ekranlarının prompt yazılırken verilen kararları
- [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]] — aynı ekranın kod ayrıntıları
- [[acik-kararlar]] — telefonda denenecekler

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-30 21:52 – 21:56 — çelişki, üç seçenek ve kullanıcının cevabı
- Aynı oturum, 2026-12-30 22:20 — docs/05'e işlendiğinin bildirilmesi

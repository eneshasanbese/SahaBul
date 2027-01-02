---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [pdd, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/prompts/RUNBOOK.md
---

# Prompt'lar 40 maddelik sırayla yazılır

> Prompt'ların sırası ve kapsamı RUNBOOK'tadır; agent her prompt işinden önce oraya bakar.

## Karar
Liste [RUNBOOK.md](../../docs/prompts/RUNBOOK.md) dosyasındadır, 00'dan 39'a kadar gider.

- Backend ve ekranlar ayrı prompt'lardır. API'yi backend prompt'u tanımlar, ekran prompt'u ona gönderir.
- Ekran 7, 8 ve 9 ayrı prompt'larla yazılır (20, 21 ve 25).
- Agent'ın her prompt işinden önce listeyi okuması [AGENTS.md](../../AGENTS.md) kuralıdır.

## Bağlam
Kullanıcı dokümanların baştan sona okunup prompt'ların sıralı listesinin çıkarılmasını, listenin projede tutulmasını ve agent'ın sürekli ona bakmasını istedi. Bölünmeyi ve sırayı agent önerdi, kullanıcı listeyi onayladı.

## Gerekçe
- Sıra bağımlılıklara göredir: bir prompt, kendinden önceki bütün prompt'ların bittiğini varsayar.
- Bir prompt tek oturumda uygulanıp test edilebilecek büyüklükte tutulur.

## Vazgeçilen seçenekler
- **2. parçayı tek prompt yazmak:** Ekran 7'deki Filtrele penceresi yoğun olduğu için ekranlar ayrıldı.

## Sonuçlar
- Kapsam script'le kontrol edildi: 75 gereksinimin ve 24 ekranın hepsi listededir.
- Birkaç prompt'a yayılan işler listenin altındaki ayrı tablodadır.
- Durum sütunu çalışma içindi; 2027-01-02'de kaldırıldı: [[2027-01-02-runbook-durum-tutmaz]].
- RUNBOOK'a gereken araçlar ve hesaplar eklendi; başlangıç mesajı ve son kontrol bölümleri henüz yazılmadı.

## Bağlantılar
- [[2026-12-26-prompt-sablonu]] — prompt'ların biçimi
- [[2026-12-24-docs-modules-kaldirildi]] — uygulama ayrıntısının prompt'larda durması
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — ayrı prompt'lara bölünen 2. parça
- [[acik-kararlar]] — prompt'lardan önce cevaplanacak sorular
- [[2026-12-26-once-promptlar-sonra-kod]] — kodun bütün prompt'lardan sonra yazılması
- [[2026-12-28-kod-asamasi-duzeni]] — sıranın uygulanma kuralları
- [[2027-01-02-runbook-durum-tutmaz]] — Durum sütununun kaldırılması

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 12:05 — liste ve AGENTS.md isteği
- Aynı oturum, 2026-12-26 12:10 — listenin sunulması
- Aynı oturum, 2026-12-26 12:24 — "listeyi onaylıyorum"
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-26 11:18 ve 11:25 — ekran başına prompt önerisi
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 12:48 ve 13:23 — araçların ve hesapların eklenmesi
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2027-01-02 10:42 — Durum sütununun kaldırılması

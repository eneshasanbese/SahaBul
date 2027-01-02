---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [pdd, calisma-duzeni, teslim]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
tarih: 2027-01-02
karar_veren: kullanici
yetkili_kaynak: docs/prompts/RUNBOOK.md
---

# RUNBOOK durum tutmaz, docs tek başına kurulum için yeter

> Durum sütunu kalktı; sıradaki, kabul kriterleri henüz geçmeyen ilk prompt'tur.

## Karar
- [RUNBOOK'taki](../../docs/prompts/RUNBOOK.md) Durum sütunu ve açıklaması kaldırıldı. Sıradakinin nasıl bulunacağı RUNBOOK'un "Kurallar" bölümündedir; cümleyi kullanıcı yazdı.
- [AGENTS.md](../../AGENTS.md) ve `pdd-recorder` bu kurala bağlandı, tabloya durum yazmazlar.
- [docs/01](../../docs/01-project-overview.md) en başta RUNBOOK'a gönderir.
- Ortak parçalarda ekran okuyucunun okudukları [docs/05'e](../../docs/05-ui-ux-guidelines.md) tablo olarak eklendi.
- [README](../../README.md) uygulamanın canlıda olduğunu ve backend kodunun SahaBul-Web'de durduğunu kısaca söyler.

## Bağlam
Kullanıcı, yalnız `docs/` verilen başka bir ajanın neredeyse aynı projeyi çıkarıp çıkaramayacağını sordu. Agent dokümanları iki deponun koduyla karşılaştırdı: kurulumu engelleyen eksik çıkmadı, küçük eksikler listelendi. Kullanıcı ilk üçünü yaptırdı. Projeyi baştan kurduran bir deneme yapılmadı.

## Gerekçe
- 40 satırın hepsi "Uygulandı" yazıyordu; kodu olmayan ajan işin bittiğini sanabilirdi.
- Hoca yalnız bu depoya bakarsa boş `backend/` klasörünü görüp kodu bulamayabilirdi.

## Vazgeçilen seçenekler
- **Üç dolu simgenin çizimini dokümana koymak:** Hangi paketten alınacağı yazıyor; agent böyle kalmasını önerdi.
- **"Geri" ve "Filtrele" yazılarını prompt 20 ve 21'den silmek:** Çelişki yok, yalnız tekrar; kullanıcı kalmasını istedi.
- **README'de ayrıntı vermek:** Kullanıcı yalnız belirtmenin yeterli olduğunu söyledi.

## Sonuçlar
- Durum bilgisi artık yalnız wiki'dedir: [[acik-kararlar]].
- Prompt ile kod arasında bulunan 12 küçük fark aynı gün düzeltildi: 11'i doküman satırı, biri eksik testti. Uygulama kodu değişmedi.

## Bağlantılar
- [[2026-12-26-prompt-sirasi]] — Durum sütununu çalışma için koyan karar
- [[2026-12-28-kod-asamasi-duzeni]] — "Uygulandı" şartının kullanıldığı aşama
- [[2026-12-28-tek-backend-sahabul-web-deposunda]] — README'nin gönderdiği depo
- [[acik-kararlar]] — sunum gününe kalan işler
- [[2026-12-29-mobil-temel-ve-hesap-oturumu]] — kararın verildiği oturum

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2027-01-02 09:53 – 10:42 — inceleme ve kullanıcının ilk üç eksiği yaptırması
- Aynı oturum, 2027-01-02 10:57 — AGENTS.md'nin düzeltilmesi, sıradaki prompt cümlesi, tekrarın kalması
- Aynı oturum, 2027-01-02 11:04 — README isteği

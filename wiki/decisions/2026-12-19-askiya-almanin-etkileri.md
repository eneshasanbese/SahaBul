---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [yetki, rezervasyon, ilan]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Askıya alma yeni işlemi durdurur, oynanacak maçı bozmaz

> Sahip askıdayken yeni satış durur, oyuncu askıdayken ilanı kapanır; mevcut rezervasyonlar geçerli kalır.

## Karar
- **Sahip askıda:** Sahalar gizlenir, yeni rezervasyon alınmaz; çalışan yalnız takvimi görür ve iptal eder.
- **Oyuncu askıda:** Açık ilanı kapanır, cevaplanmamış istekler düşer; kabul edilmiş katılımlar geçerli kalır.

Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-61, FR-70 ve FR-71.

## Bağlam
FR-61 yalnız oturumun kapandığını ve rezervasyonların geçerli kaldığını söylüyordu.

## Gerekçe
- Askı geri alınabilir bir işlemdir; kalkınca işletme eski hâline döner.
- Sorunlu rezervasyonu yönetici tek tek iptal edebilir.
- Askıdaki oyuncu isteklere cevap veremez; açık ilanı diğer oyuncuları boşuna bekletirdi.

## Vazgeçilen seçenekler
- **Sahip askıya alınınca her şeyi iptal etmek:** Yanlış veya kısa bir askı geri alınamazdı.
- **Yalnız sahibin etkilenmesi:** İşletme satışa devam eder, askı işe yaramazdı.
- **Askıdaki oyuncunun ilanına dokunmamak:** İstekler maça 30 dakika kalana kadar cevapsız beklerdi.
- **Askıdaki oyuncuyu kabul edildiği maçtan çıkarmak:** İlan sahibi maça az kala eksik kalabilirdi.

## Sonuçlar
- Sahip askıya alınmadan önce ayrılmış saat süresi içinde ödenebilir. Bunu agent önerdi, kullanıcı açıkça onayladı.

## Bağlantılar
- [[2026-12-19-yonetici-rezervasyon-iptali]] — sorunlu rezervasyonun iptali
- [[2026-12-19-tek-yonetici-hesabi]] — askıya alınamayan hesap
- [[2026-12-18-oyuncu-ilani-kurallari]] — ilanın kapanma kuralları
- [[2026-12-19-veritabaninda-oturum-kaydi]] — oturumun hemen kapanması
- [[2026-12-23-ilan-kapaninca-bildirim]] — askıda kapanan ilanın bildirimi
- [[2026-12-25-oyuncu-ekranlari-kurallari]] — askıda kapanan ilanda yazan metin
- [[2026-12-26-yonetici-ekranlari-kurallari]] — hangi hesapların askıya alınabildiği
- [[2026-12-26-bildirim-metinleri]] — askının ilan bildiriminde yazmaması
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — askıdaki işletmenin sahasındaki ilan ve değerlendirme
- [[2026-12-27-kullanici-ve-sikayet-ayrintilari]] — dolmuş ilan ve bekleyen ödeme

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 12:48 — sahibin askıya alınması
- Aynı oturum, 12:55 — oyuncunun askıya alınması
- Aynı oturum, 13:50 — taslağın ve agent önerilerinin onayı

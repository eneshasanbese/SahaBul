---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [yetki, rezervasyon]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Sistem yöneticisi rezervasyonları görür ve iptal edebilir

> Yönetici her işletmenin rezervasyonlarını görür, gerekçe yazarak iptal eder ve ücretin tamamı iade edilir.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-69 ve [proje tanımı](../../docs/01-project-overview.md), Kural 6.

## Bağlam
Yöneticinin rezervasyonlarla ilgili bir yetkisi yazmıyordu. Agent hiç görmemesini önerdi, kullanıcı görmesini ve iptal edebilmesini seçti.

## Gerekçe
- Kullanıcı ayrıca gerekçe belirtmedi. Seçenek, işletme ortadan kaybolursa çözüm olacağı açıklamasıyla sunuldu.

## Vazgeçilen seçenekler
- **Ne görmesi ne iptal etmesi:** Anlaşmazlıkta kayda uygulamadan bakılamazdı.
- **Yalnız görmesi:** Gerekince iptal edemezdi.

## Sonuçlar
- Müşteri adı ve telefonu yöneticiye de açılır.
- Yönetici için ek ekran, oyuncu ve işletme için ek bildirim gerekir.

## Bağlantılar
- [[2026-12-18-roller-ve-isletme-onayi]] — yöneticinin diğer yetkileri
- [[2026-12-18-iptal-siniri-3-saat]] — oyuncunun iptal kuralı
- [[2026-12-19-askiya-almanin-etkileri]] — askıdaki işletmenin rezervasyonlarını iptal yolu

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 12:45 — kullanıcının seçimi
- Aynı oturum, 13:50 — taslağın onayı

---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [yorum, yetki]
kaynak:
  - wiki/raw/sessions/aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de.2026-12-18.jsonl
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/01-project-overview.md
---

# Yorum hakkı rezervasyon kaydından belirlenir

> Yorumu, rezervasyonunun saati geçmiş oyuncu yazar; yorumlara oyuncular ve kendi sahaları için işletme sahibi cevap verir.

## Karar
Yorum hakkını backend, rezervasyon kaydına bakarak belirler. Kuralın güncel hâli: [proje tanımı](../../docs/01-project-overview.md), 4. bölüm.

Gereksinimler yazılırken kural genişledi; ayrıntılar [işlevsel gereksinimler](../../docs/02-functional-requirements.md), 8. bölümdedir:
- Değerlendirme zorunlu değildir; yapılırsa puan ve yorum birlikte gönderilir.
- Bir yoruma birden çok cevap yazılabilir; giriş yapmış her oyuncu cevap verebilir.

## Bağlam
İlk taslakta "maçı tamamlanan oyuncu" yazıyordu. Kullanıcı bunun nasıl kontrol edileceğini sorunca ifade ölçülebilir bir kurala çevrildi. Sahibin yorumları görüp cevaplamasını kullanıcı istedi.

Agent sonradan yorum başına tek cevap ve isteğe bağlı yorum önerdi; kullanıcı ikisini de yukarıdaki gibi değiştirdi.

## Gerekçe
- Kimsenin elle "maç bitti" demesi gerekmez; rezervasyonun durumu ve bitiş saati yeterlidir.
- Sahip yorumu silemez, böylece beğenmediği yorumu yok edemez. Uygunsuz yorumu sistem yöneticisi kaldırır.

## Vazgeçilen seçenekler
- **İşletmenin "gelmedi" işaretiyle yorumu engellemesi:** Kötü yorumdan kaçmak için kullanılabilirdi.

## Sonuçlar
- Sistem, oyuncunun sahaya gerçekten gittiğini bilemez.
- Telefonla rezervasyon yapan ve ilanla maça katılan kişiler yorum yazamaz. İlanla katılan oyuncu, giriş yapmış her oyuncu gibi yorumlara cevap yazabilir.
- Cevaplar da şikâyet edilebilir ve yönetici tarafından kaldırılabilir. Bunu agent ekledi ve bildirdi; kullanıcı itiraz etmedi.
- Cevaplar tek seviyelidir: cevaba cevap yazılamaz. Kendi yorumuna cevap yazan oyuncuya bildirim gitmez. İkisini kullanıcı ekledi.

## Bağlantılar
- [[2026-12-18-roller-ve-isletme-onayi]] — rollerin yetkileri
- [[2026-12-18-iptal-siniri-3-saat]] — "gelmedi" işaretinden vazgeçilmesi
- [[2026-12-18-kapsama-oyuncu-bulma-eklendi]] — kapsam kararı
- [[2026-12-19-saha-ve-sikayet-yetkileri]] — yorumu kimin şikâyet edebildiği
- [[2026-12-20-sikayet-nedeni-ve-sonucu]] — şikâyetin sonucu ve kaldırılan yorum
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — görünmeyen sahada değerlendirme ve cevap

## Kaynaklar
- Oturum `aacd7e1b-7f8c-488e-b502-5f6cd8dbb9de`, 2026-12-18 14:48 — sahibin yorumlara cevap vermesi
- Aynı oturum, 14:49 — kontrol yönteminin sorulması
- Aynı oturum, 14:50 — kullanıcı onayı
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 22:52 — puan ve yorumun birlikteliği, çoklu cevap
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:36 — tek seviyeli cevap ve bildirim

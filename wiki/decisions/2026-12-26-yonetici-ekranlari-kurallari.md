---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [arayuz, yonetici, sikayet, yetki]
kaynak:
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Yönetici ekranlarının kuralları

> Onay geri alınamaz, yönetici bildirim yerine rozet görür, her şikâyet ayrı kapanır; kapanmış ilan da kaldırılabilir, kaldırılan yorumun cevaplarındaki şikâyetler birlikte kapanır.

## Karar
Ayrıntı [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 9. bölümünde; kurallar [FR-12, 61, 62, 63 ve 75](../../docs/02-functional-requirements.md)'te. FR-75 bu parçada eklendi.

- **Başvuru:** İşletme onayı geri alınamaz. Bekleyen başvurular son gönderilme tarihine göre sıralanır, en eskisi üstte.
- **Bildirim:** Yöneticiye bildirim gitmez; bekleyen başvuru ve şikâyet sayısını alt menüdeki rozette görür.
- **Arama:** Kullanıcılar ad ve e-postayla, onaylı işletmeler adla aranır.
- **Askıya alma:** Doğrulanmamış ve pasif hesap da askıya alınabilir. Yönetici hesabı listede görünmez.
- **Şikâyet:** Her şikâyet ayrı karttır. Ret yalnız o şikâyeti kapatır; sonuç sonradan değiştirilemez.
- **Kaldırılan yorum ve cevabı** yalnız yönetici, sonuçlanan şikâyetin ayrıntısında görür.
- **Kapanmış ilan** da kaldırılabilir; kapanma nedeni "yönetici kaldırdı" olur.
- **Yorum kaldırılınca** altındaki cevapların bekleyen şikâyetleri de "İçerik kaldırıldı" sonucuyla kapanır.
- **Girişten sonra** yöneticiye İşletmeler, oyuncuya Sahalar açılır; saat seçerken giriş yapan oyuncu aynı saha sayfasına döner.

## Bağlam
5. parça da depo dışında yazıldı ve dört doküman olarak geldi. Agent yeni kuralları listeledi; kullanıcı hepsini kendisinin verdiğini doğruladı. Kapanmış ilan, cevapların şikâyetleri ve oyuncunun ilk ekranı dokümanda yazmıyordu; agent önerdi, kullanıcı kabul etti.

## Gerekçe
Kullanıcı gerekçe belirtmedi; dokümanı yazan oturumun kaydı bu bilgisayarda yok. Agent'ın bulduğu iki eksiğin nedeni:
- Yönetici şikâyete baktığında ilan zaten kapanmış olabilir.
- Yorum kaldırılınca cevaplar da görünmez olur, ama şikâyetleri bekleyen listesinde kalırdı.

## Vazgeçilen seçenekler
O oturumda konuşulan seçenekler bilinmiyor. Agent'ın üç önerisinde başka seçenek konuşulmadı.

## Sonuçlar
- [Veritabanı tasarımına](../../docs/04-database-design.md) başvurunun son gönderilme zamanı (`submitted_at`) eklendi, [yetki tablosuna](../../docs/06-authentication-authorization.md) işletme ve kullanıcı listeleme.
- Kapanmış ilan kaldırılınca yeni bildirim gitmez: bildirim, ilan kapandığı anda gönderilir (FR-58). Bu açıklamayı agent ekledi.
- 24 ekranın hepsi arayüz dokümanında ayrıntısıyla yazılı.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan girişten sonraki ekran sorusu
- [[2026-12-24-arayuz-parca-parca-cizimle]] — parçaların süreci
- [[2026-12-20-sikayet-nedeni-ve-sonucu]] — şikâyetin önceki kuralları
- [[2026-12-23-ilan-kapaninca-bildirim]] — ilan kapanınca giden bildirim
- [[2026-12-19-tek-yonetici-hesabi]] — askıya alınamayan yönetici hesabı
- [[2026-12-19-askiya-almanin-etkileri]] — askının etkileri
- [[2026-12-19-onay-oncesi-ve-sonrasi-sahip]] — başvuru ve onayın önceki kuralı
- [[2026-12-27-kullanici-ve-sikayet-ayrintilari]] — sonradan eklenen ayrıntılar

## Kaynaklar
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-26 00:08 — kararların ve üç önerinin listelenmesi
- Aynı oturum, 2026-12-26 00:10 — "evet, kararlar benim, önerilerini de kabul ediyorum"

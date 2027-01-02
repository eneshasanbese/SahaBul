# SahaBul: Proje Tanımı

Projeyi kurmaya [kurulum rehberinden](prompts/RUNBOOK.md) başlanır: gereken araçlar, prompt'ların sırası ve kod yazılmadan önce sorulacak soru oradadır.

## 1. Konu

SahaBul, halı saha işletmelerini tek yerde toplayan bir mobil rezervasyon uygulamasıdır. Oyuncu, sahaların boş ve dolu saatlerini görür ve kimseyi aramadan yerini ayırtır.

## 2. Çözdüğü sorun

Saha kiralamak için işletmeyi telefonla aramak gerekir. Oyuncu hangi saatin boş olduğunu aramadan bilemez ve her işletmeyi ayrı ayrı arar.

## 3. Roller

| Rol | Ne yapar |
|---|---|
| Oyuncu | Saha arar, rezervasyon ve ödeme yapar, iptal eder, puan ve yorum yazar, oyuncu ilanı açar veya ilana katılır |
| İşletme sahibi | Çalışanın bütün işlerini yapar; ayrıca fiyatları, işletme bilgilerini ve çalışanları yönetir, raporları görür, kendi sahalarına yapılan yorumları görür ve cevaplar |
| Çalışan | Takvimi, çalışma saatlerini ve saha bilgilerini yönetir, telefonla gelen rezervasyonu girer, rezervasyon iptal eder, saat kapatır, işletmesinin sahalarındaki uygunsuz yorum ve cevapları şikâyet eder |
| Sistem yöneticisi | İşletme başvurularını onaylar veya reddeder, kullanıcıları yönetir, şikâyetleri inceler, uygunsuz yorum, cevap ve ilanları kaldırır, işletmelerin rezervasyonlarını görür ve gerekirse iptal eder |

## 4. Temel kurallar

1. İşletme, başvurusu onaylanana kadar oyunculara görünmez.
2. Takvimde uygulamadan ve telefonla yapılan bütün rezervasyonlar yer alır. Aynı saat iki kez verilemez.
3. Seçilen saat ödeme için 5 dakika ayrılır. Ödeme başarılıysa rezervasyon, işletme onayı beklenmeden kesinleşir; süresi içinde ödenmezse saat boşalır.
4. Telefonla gelen rezervasyonun ücreti tesiste ödenir.
5. Oyuncu, maça 3 saat kalana kadar iptal ederse ücretin tamamı iade edilir. Sonrasında iptal ve iade yoktur.
6. İşletme veya sistem yöneticisi gerekçe yazarak iptal edebilir; ücretin tamamı iade edilir. Telefon rezervasyonunun ücreti tesiste ödendiği için uygulamadan iade yapılmaz.
7. Oyuncu, uygulamadan yaptığı ve iptal edilmemiş bir rezervasyonun bitiş saati geçtikten sonra, o rezervasyon için bir kez puan ve yorum yazabilir. İşletme sahibi yalnız kendi sahalarına yapılan yorumlara cevap verebilir.
8. Oyuncu ilanını yalnız kesinleşmiş rezervasyonun sahibi açar; katılma isteklerini kabul veya reddeder.

## 5. Kapsam

- Kayıt, giriş ve profil
- İşletme başvurusu ve onayı
- Saha, fiyat, çalışma saati ve çalışan yönetimi
- Saha arama, filtreleme ve favoriler
- Rezervasyon, ödeme, iptal ve iade
- Puan ve yorum
- Oyuncu bulma ilanları
- Bildirimler
- İşletme için doluluk ve gelir raporları

Ödeme, backend'deki test ödeme modülüyle çalışır; gerçek para çekilmez.

## 6. Kapsam dışı

- Gerçek para tahsilatı ve işletmelere para aktarımı
- Takım kurma, turnuva ve uygulama içi mesajlaşma
- Halı saha dışındaki sporlar

# SahaBul

SahaBul, halı saha işletmelerini tek yerde toplayan bir mobil rezervasyon uygulamasıdır. Oyuncu, sahaların boş ve dolu saatlerini görür ve kimseyi aramadan yerini ayırtır. Mobil uygulama Flutter, backend Spring Boot ile yazılmıştır.

Uygulama canlıdadır: telefon, internetteki gerçek backend'e bağlanır. Mobil uygulamanın kodu bu depodadır; backend'in kodu [SahaBul-Web](https://github.com/eneshasanbese/SahaBul-Web) deposundaki `backend/` klasöründedir.

| Rol | Ne yapar |
|---|---|
| Oyuncu | Saha arar, rezervasyon ve ödeme yapar, puan ve yorum yazar, maçına oyuncu arar veya ilana katılır |
| İşletme sahibi | Sahalarını, fiyatlarını ve çalışanlarını yönetir, takvimi ve raporları görür, yorumları cevaplar |
| Çalışan | Takvimi, çalışma saatlerini ve saha bilgilerini yönetir, telefonla gelen rezervasyonu girer |
| Sistem yöneticisi | İşletme başvurularını, kullanıcıları ve şikâyetleri inceler |

## Kurulum

1. Android 7.0 veya üstü olan telefonda [son sürümün sayfasını](https://github.com/eneshasanbese/SahaBul/releases/latest) aç ve `.apk` dosyasını indir.
2. Dosyayı aç. Telefon izin isterse, dosyayı açtığın uygulama için "bilinmeyen uygulama yükleme" iznini ver.
3. SahaBul'u aç. İnternet gerekir.

Bir süre kullanılmayan backend uyur; ilk açılışta cevap vermesi bir dakikadan uzun sürebilir.

## Ödeme

Ödeme test ortamıdır, para çekilmez. **Gerçek kart bilgisi girme;** yalnız [test kartları](docs/03-technical-architecture.md#8-ödeme) çalışır.

## Dokümanlar

| Doküman | Ne anlatır |
|---|---|
| [Proje tanımı](docs/01-project-overview.md) | Konu, roller, temel kurallar ve kapsam |
| [İşlevsel gereksinimler](docs/02-functional-requirements.md) | Uygulamanın yaptığı her şey, numaralı maddelerle |
| [Teknik mimari](docs/03-technical-architecture.md) | Teknolojiler, klasörler, API kuralları ve yayınlama |
| [Veritabanı tasarımı](docs/04-database-design.md) | Tablolar, alanlar ve ilişkiler |
| [Ekranlar ve arayüz](docs/05-ui-ux-guidelines.md) | 24 ekran, aralarındaki geçişler ve görsel kurallar |
| [Kimlik doğrulama ve yetki](docs/06-authentication-authorization.md) | Oturum ve hangi rolün hangi işlemi yapabildiği |

## Projeyi baştan kurmak

Proje, yapay zekâya sırayla verilen prompt'larla geliştirilir. Prompt'ların listesi, gereken programlar ve kurulum adımları [kurulum rehberindedir](docs/prompts/RUNBOOK.md).

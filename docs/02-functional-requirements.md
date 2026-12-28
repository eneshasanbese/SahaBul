# SahaBul: İşlevsel Gereksinimler

Temel kurallar [proje tanımının](01-project-overview.md) 4. bölümündedir; buradaki "Kural N" oraya gönderir. Bütün saatler Türkiye saatidir.

## 1. Hesap ve oturum

- **FR-01** Kişi ad, e-posta, telefon ve parolayla kaydolur; hepsi zorunludur.
  - Telefon, Türkiye cep telefonu numarasıdır. Ekranda +90 sabit durur, kişi 5 ile başlayan 10 haneyi yazar. Numara `+905XXXXXXXXX` biçiminde saklanır; biçimi backend de kontrol eder. Numaranın kişiye ait olduğu doğrulanmaz.
  - Aynı telefon numarasıyla ikinci hesap açılamaz. Numara, kayıt formu gönderilince kontrol edilir; e-postası doğrulanmış bir hesapta kullanılıyorsa kayıt reddedilir ve kod gönderilmez. E-postası doğrulanmamış hesabın numarası dolu sayılmaz. Numara, kod doğrulanırken yeniden kontrol edilir.
  - Aynı e-postayla ikinci hesap açılamaz. İki istisna vardır:
    - **Doğrulanmamış hesap:** Sahibi aynı e-postayla yeniden kaydolabilir. Yeni ad, telefon, parola ve rol eskilerinin yerine geçer ve yeni kod gönderilir. Son kodun üstünden 60 saniye geçmediyse yeni kod gönderilmez, eldeki kod geçerli kalır (FR-04).
    - **Pasif hesap (FR-14):** Sahibi aynı e-postayla kaydolup kodu doğrulayınca yeni hesap açılmaz, pasif hesap seçtiği rolle ve yeni parolayla yeniden açılır. Kod doğrulanana kadar hesap pasif kalır ve bilgileri değişmez.

    Askıdaki hesap bu yollarla açılamaz.
  - Kayıt reddedilince neden ilgili alanın altında yazar; iki neden birlikte varsa ikisi de gösterilir:
    - E-posta, bu istisnaların dışında bir hesapta kayıtlıysa: "Bu e-posta adresiyle kayıtlı bir hesap var." (`EMAIL_ALREADY_REGISTERED`)
    - Telefon kayıtlıysa: "Bu telefon numarası başka bir hesapta kayıtlı." (`PHONE_ALREADY_REGISTERED`)
  - Kod girilirken numara bu arada başka hesapta doğrulanmışsa kayıttaki telefon hatası döner (`PHONE_ALREADY_REGISTERED`, "Bu telefon numarası başka bir hesapta kayıtlı.") ve kişi kayıt formuna döner.
  - Kayıt ekranının e-postanın kayıtlı olduğunu söylemesi bilinçli bir tercihtir. Giriş ve parola sıfırlama ekranları bunu söylemez (FR-05); tek istisna giriş kilididir (FR-07).
- **FR-02** Kayıtta "oyuncu" veya "işletme sahibi" seçilir. Her hesabın tek rolü vardır. Sistem yöneticisi hesabı uygulamadan açılamaz.
- **FR-03** Parola en az 8 karakterdir, en az bir harf ve bir rakam içerir. En çok 72 bayt olabilir (72 İngilizce harf; Türkçeye özgü harfler 2 bayttır), çünkü BCrypt daha uzununu işlemez.
- **FR-04** E-posta 6 haneli kodla doğrulanır; doğrulanmamış hesap giriş yapamaz. Kod doğrulanana kadar kayıt tamamlanmış sayılmaz; doğrulanınca oturum açılır, yeniden giriş istenmez. Kod 10 dakika geçerlidir ve 5 yanlış denemede geçersiz olur. Yeni kod 60 saniyede bir istenebilir.
- **FR-05** Parola aynı kod yöntemiyle üç adımda sıfırlanır: e-posta yazılır, kod doğrulanır, yeni parola girilir. Kod doğrulanmadan yeni parola istenmez; backend, parolayı değiştirirken kodu yeniden kontrol eder. Sıfırlanınca açık oturumların hepsi kapanır. Kod yalnız e-postası doğrulanmış hesaba gönderilir. Ekran, e-postanın kayıtlı olup olmadığını söylemez; her durumda aynı yazıyı gösterir: "Bu e-postayla doğrulanmış bir hesap varsa kod gönderildi." Kod gönderilemese veya 60 saniye dolmadan yeniden istense de aynı yazı çıkar.
- **FR-06** Uygulama kapatılıp açılınca oturum sürer; 30 gün kullanılmayan oturum kapanır. Çıkış yapılınca oturum backend'de de geçersiz olur.
- **FR-07** Art arda 5 yanlış parolada hesaba giriş 15 dakika kilitlenir. Kilit sürerken parolaya bakılmaz: doğru parolayla da girilemez ve her denemede kilit yazısı çıkar. Parola sıfırlanınca kilit kalkar.
- **FR-08** Kullanıcı adını, telefonunu ve parolasını ayrı ayrı değiştirir. Telefon FR-01'deki biçimdedir, kodla doğrulanmaz; başka hesapta kullanılan numara FR-01'deki telefon hatasıyla reddedilir. Parola değiştirilirken önce mevcut parola, sonra FR-03'e uyan yeni parola girilir; mevcut parola yanlışsa parola değişmez. Yöneticinin adı "admin"dir ve değiştirilemez. Yöneticinin telefonu yoktur.
- **FR-09** Giriş yapmamış kişi saha arar; saha ayrıntısını, fiyatı, yorumları ve boş/dolu saatleri görür. Diğer bütün işlemler giriş ister.
- **FR-10** Her işlemin yetkisini backend de kontrol eder; yetkisiz istek reddedilir.

## 2. İşletme ve çalışan

- **FR-11** İşletme sahibi; işletme adı, telefon, il, ilçe, açık adres ve vergi numarasıyla başvurur. Bir sahibin tek işletmesi olur, işletmenin birden çok sahası olabilir.
  - İşletme telefonu için sahip önce "Cep telefonu" veya "Sabit hat / 0850" seçer ve 10 haneyi yazar. Numara alanında +90 yazmaz; kişi yalnız kendi yazdığı numarayı görür.
  - Cep telefonu 5 ile, sabit hat 2, 3 veya 4 ile başlar. 850 ile başlayan numara da "Sabit hat / 0850" seçeneğinde kabul edilir.
  - Seçime uymayan numara kabul edilmez ve nedeni alanın altında yazar.
  - Numara +90 ve 10 hane olarak saklanır; seçilen tür ayrıca saklanmaz. Biçimi backend de kontrol eder.
  - İşletme telefonu birden çok işletmede kullanılabilir.
  - Vergi numarası en çok 30 hanedir; boşluksuz ve yalnız rakam olarak saklanır. Aynı vergi numarasıyla ikinci işletme başvuramaz. Reddedilmiş başvurular bu kontrole girmez; yeniden gönderilirken numara yine kontrol edilir.
- **FR-12** Sistem yöneticisi başvuruyu onaylar veya gerekçe yazarak reddeder. Reddedilen başvuru düzeltilip yeniden gönderilebilir; karar bekleyen başvuru değiştirilemez. Onay geri alınamaz. Onaylanana kadar sahip yalnız başvurusunu yönetir.
- **FR-68** Onaydan sonra sahip; işletme adını, telefonu, ili, ilçeyi ve adresi yeniden onay almadan değiştirir. Telefon FR-11'deki biçimdedir. Vergi numarası değiştirilemez.
- **FR-13** Sahip çalışan davet ederken kaç çalışan aradığını ve davet edeceği en çok 10 kişinin adını ve e-postasını girer. Aranan sayı, davet edilen kişi sayısından fazla olamaz. Her kişiye 6 haneli kod gider. Kodu gönderilemeyen kişi ayrı işaretlenir, diğerlerinin daveti geçerli kalır; sahip işaretli kişiye yeni kod gönderebilir. Kod hiç kimseye gönderilemezse davet kaydedilmez. Davet 7 gün geçerlidir. Kod 5 yanlış denemede geçersiz olur; sahip yenisini gönderebilir. Sahip, davet ettiği bir kişinin henüz kabul edilmemiş davetini iptal edebilir; diğer kişilerin daveti geçerli kalır ve aranan sayı değişmez.
- **FR-66** Daveti ilk kabul edenler, aranan sayı dolana kadar çalışan olur. Son yeri, isteği backend'de ilk işlenen kişi alır. Sayı dolunca kalan davetler geçersiz olur; geç kalan "Kontenjan doldu" cevabını alır ve rolü değişmez.
- **FR-67** Davet şöyle kabul edilir:
  - Giriş yapmamış kişi önce e-postasını ve davet kodunu girer. Kod doğrulanmadan başka bilgi istenmez; doğrulanınca hesabının durumuna göre aşağıdaki bilgiler sorulur. Kodun doğrulanması yer ayırmaz; daveti kabul ederken backend kodu ve kontenjanı (FR-66) yeniden kontrol eder.
  - Hesabı olmayan veya e-postasını doğrulamamış kişi, daveti kodla kabul ederken telefonunu (FR-01'deki kurallarla) ve parolasını girer; çalışan hesabı davette yazan adla ve oturumu açılır.
  - Oyuncu hesabı olan kişi giriş yapıp kodu girer; hesabının rolü çalışan olur, parolası değişmez. Giriş yapmadan e-postasını ve doğru kodu girerse giriş yapması istenir; girişten sonra kodu yeniden yazmaz.
  - Pasif hesabın sahibi kodu girip yeni parolasını belirler; adı ve telefonu değişmez, hesap çalışan olarak açılır (FR-14) ve oturumu başlar.
  - Oyuncunun ayırdığı saat, gelecek rezervasyonu, açık ilanı, cevaplanmamış isteği veya katılacağı maç varsa davet kabul edilmez ve bunlar listelenir. Başlamış maç engel olmaz.
  - Sahip, yönetici, askıdaki hesap ve bir işletmede çalışan kişi daveti kabul edemez. Kod doğruysa nedenini görür. Davet eden işletmenin sahibi askıdaysa neden yazılmaz, işletmeyle görüşmesi istenir.
- **FR-14** Çalışan tek işletmeye bağlıdır. Sahip çalışanı çıkarınca erişimi hemen kesilir ve yeri eski davetle doldurulamaz.
  - Önceden oyuncu olan hesap yeniden oyuncu olur ve eski kayıtlarını görür.
  - Davetle açılmış hesap pasif olur ve giriş yapamaz. Yeni bir davet kabul edilip parola yeniden belirlenince çalışan olarak, yeniden kaydolununca (FR-01) oyuncu veya işletme sahibi olarak açılır.
  - Pasifken oyuncu olarak açılan hesap artık oyuncu hesabı sayılır; yeniden çalışan olup çıkarılırsa oyuncuya döner.
  - Çalışanken yapılan işlemlerin kayıtları ve bu kayıtlardaki ad değişmez.

## 3. Saha, fiyat ve çalışma saati

- **FR-15** Sahip ve çalışan saha bilgilerini yönetir: ad, açıklama, açık/kapalı saha, kaça kaç oynandığı (5'e 5 ile 11'e 11 arası), duş ve otopark olup olmadığı, en çok 5 fotoğraf. Fotoğraflardan biri kapaktır ve saha listelerinde görünür. Saha ekleme, yayına alma ve yayından kaldırma yalnız sahiptedir. Yeni saha yayında başlamaz; sahip yayına alınca yayınlanır.
- **FR-16** Sahip ve çalışan, her saha için haftanın her gününe açılış ve kapanış saati girer veya o günü kapalı işaretler. Saatler tam saattir; kapanış ertesi güne taşabilir (ör. 16:00-02:00).
  - Değişiklik bugünden veya ileri bir tarihten başlatılabilir. Geçmiş günlerin saatleri değişmez. Yedi günün saatleri birlikte, seçilen başlangıç tarihiyle kaydedilir.
  - İleri tarihli değişiklik, istenen saatler aynı başlangıç tarihiyle yeniden kaydedilerek geri alınır.
  - Açılış ve kapanış aynıysa saha 24 saat açıktır.
  - Bir günün kapanışı ertesi günün açılışını geçemez; yoksa aynı saat iki güne birden ait olur ve fiyatı belirsiz kalır.
  - Değişikliğin başladığı gün, önceki çalışma gününün gece yarısından sonraki eski saatleri de sürer; yeni açılış daha erkense o saatte biter. Örnek: cuma 16:00-02:00 iken cumartesiden başlayarak 24 saat açık yapılırsa cumartesi 00:00 yeni saatlere aittir.
- **FR-17** Sahip, saha başına 4 saatlik fiyat ve akşamın başlangıç saatini girer: hafta içi gündüz, hafta içi akşam, hafta sonu gündüz, hafta sonu akşam. Hafta sonu cumartesi ve pazardır. Fiyatı eksik saha oyunculara görünmez.
- **FR-18** Gece yarısından sonraki saat takvimde gerçek tarihinde görünür, fiyatı ise başladığı çalışma gününün akşam fiyatıdır. Örnek: cumartesi 00:00-01:00, cumartesi takvimindedir ve cuma akşamı fiyatıyla satılır.
- **FR-19** Fiyat değişikliği yapılmış rezervasyonları ve ödeme için ayrılmış saatleri etkilemez.
- **FR-20** Sahip ve çalışan, başlamamış boş bir saati veya art arda birden çok saati tek seferde kapatabilir. Saatlerden biri bile FR-21'e göre çakışırsa hiçbiri kapanmaz. Kapalı saatler, başlamadıysa tek tek yeniden açılır. Kapatmada en ileri gün FR-26'daki gibidir.
- **FR-21** Kapatma, çalışma saati değişikliği veya sahayı yayından kaldırma gelecekteki bir rezervasyonla çakışırsa kabul edilmez ve çakışanlar listelenir. Çalışma saati değişikliğinde, değişikliğin başladığı tarihten itibaren rezervasyonlara bakılır. Ödeme için ayrılmış ve süresi dolmamış saat de çakışma sayılır.

## 4. Arama ve favoriler

- **FR-22** Sahalar ada, ile, ilçeye, tarih ve saate, fiyat aralığına ve puana göre aranır. Ad araması işletme adında ve saha adında yapılır; yazılan metin adın herhangi bir yerinde geçebilir. Büyük-küçük harfe bakılmaz: karşılaştırmadan önce ad da yazılan metin de Türkçe kurala göre küçük harfe çevrilir ("I" → "ı", "İ" → "i"). Metnin başındaki ve sonundaki boşluklar atılır; geriye bir şey kalmazsa ad araması yapılmaz. Tarih ve saat ancak il seçildikten sonra ve birlikte seçilebilir; ilçe isteğe bağlıdır. Tarih ve saat seçilince, seçilen il veya ilçede yalnız o saati boş olan sahalar gelir. Fiyat aralığına bakılırken tarih ve saat seçildiyse o saatin fiyatı (FR-18), seçilmediyse sahanın dört fiyatından en düşüğü kullanılır. Puan filtresinde ortalaması seçilen puandan düşük olan ve hiç puanı olmayan sahalar gelmez. Sonuçlar ortalama puana (FR-46) göre yüksekten düşüğe sıralanır; puanı eşit olanlarda yorum sayısı çok olan, o da eşitse işletme adı, o da eşitse saha adı alfabede önce gelen, o da eşitse önce eklenen saha üstte durur. Puanı olmayan sahalar sonda, işletme adına, sonra saha adına göre sıralanır; ikisi de eşitse önce eklenen üstte durur. Alfabe sırası Türk alfabesidir.
- **FR-23** Saha sayfasındaki "Yol tarifi", telefonun harita uygulamasını sahanın adresiyle açar.
- **FR-24** Oyuncu sahayı favorilerine ekler, çıkarır ve favorilerini listeler; son eklenen favori listenin en üstündedir. Oyunculara görünmez olan saha favorilerden silinmez: listede yayında olmadığı yazılarak kalır ve açılmaz; oyuncu onu favorilerden çıkarabilir. Saha yeniden görünür olunca eski hâline döner.

## 5. Rezervasyon

- **FR-25** Rezervasyon tam saatte başlayan 1 saatlik tek dilimdir. Maç, sahanın o gün geçerli çalışma saatleri içinde başlar ve biter.
- **FR-26** Oyuncu bugünden en çok 14 gün sonrasına (14. gün dahil) ve başlamamış saatlere rezervasyon yapabilir. Telefon rezervasyonunda da sınır aynıdır.
- **FR-27** Aynı saati aynı anda isteyen iki kişiden yalnız biri alır; diğerine saatin dolduğu bildirilir.
- **FR-28** Seçilen saat ödeme için 5 dakika ayrılır ve ekranda geri sayım görünür. Süre dolunca saat boşalır. Maç bu 5 dakika içinde başlasa da oyuncu süre dolana kadar ödeyebilir; FR-26'daki sınıra yalnız saat ayrılırken bakılır. Oyuncu ödeme ekranından çıkmak isterse onay sorulur; onaylarsa saat hemen boşalır. Oyuncu aynı anda tek saat ayırabilir: ödemesi bekleyen saati varken başka saat seçerse eskisi hemen boşalır, yenisi ayrılır; ayrıca onay sorulmaz. Yeni saat ayrılamazsa (ör. o anda dolmuşsa, FR-27, veya saha yayından kalkmışsa) eskisi yine boşalır ve oyuncunun ayrılmış saati kalmaz.
- **FR-29** Maça 3 saatten az kaldıysa ödeme ekranı rezervasyonun iptal ve iade edilemeyeceğini yazar. Oyuncu onay kutusunu işaretlemeden ödeyemez. Backend ödeme anındaki süreye bakar; 3 saatten az kalmışsa ve onay gelmemişse ödemeyi almaz, uygulama kutuyu gösterip onayı ister.
- **FR-30** Sahip ve çalışan telefon rezervasyonunu müşterinin adı ve telefonuyla girer; saat hemen dolar. Müşteri telefonu FR-01'deki biçimdedir; aynı numara birden çok rezervasyonda ve bir kullanıcı hesabında kullanılabilir. Yayında olmayan (FR-15) veya fiyatı eksik (FR-17) sahaya telefon rezervasyonu girilemez; backend de reddeder. Kayıt, girildiği andaki fiyatla veritabanında tutulur ve işletmenin takviminde uygulamadan yapılan rezervasyonlardan ayrı gösterilir. Takvimde 30 gün öncesine kadar geriye gidilebilir; başlamış saatlerde yalnız kayıtlara bakılır, saat kapatılamaz, açılamaz ve telefon rezervasyonu girilemez.
- **FR-31** Oyuncu gelecek, geçmiş ve iptal edilmiş rezervasyonlarını görür.

## 6. Ödeme

- **FR-32** Ödeme formu kart üzerindeki isim, kart numarası, son kullanma tarihi ve CVV ister; hepsi zorunludur.
- **FR-33** Kart numarası 16 hanedir, dörderli gruplanır ve Luhn ile kontrol edilir. Son kullanma AA/YY biçimindedir ve geçmiş olamaz. CVV 3 hanedir ve gizli yazılır.
- **FR-34** Backend aynı kontrolleri yeniden yapar ve tutarı kendisi hesaplar; uygulamadan gelen tutarı kullanmaz.
- **FR-35** "Öde" basılınca kilitlenir. Aynı istek iki kez ulaşsa da tek ödeme alınır.
- **FR-36** Ödeme başarılıysa rezervasyon kesinleşir.
- **FR-37** Kart reddedilirse nedeni gösterilir ve kalan süre içinde başka kartla denenebilir. Yalnız tanımlı test kartları kabul edilir, diğerleri reddedilir.
- **FR-38** Ödeme sırasında bağlantı koparsa uygulama sonucu backend'den sorar; sonuç öğrenilmeden yeniden ödeme başlatılmaz.
- **FR-39** Kart bilgisi yalnız HTTPS ile gönderilir; veritabanına ve loglara yazılmaz.
- **FR-40** Ödeme ekranında "Test ortamıdır, gerçek kart girmeyin" uyarısı sürekli görünür. Kullanılabilecek test kartları bu ekrandan açılan listede sonuçlarıyla yazar; oyuncu birine dokununca numarası kart alanına yazılır. T.C. kimlik numarası istenmez.

## 7. İptal ve iade

- **FR-41** Oyuncu Kural 5'e göre iptal eder: maça tam 3 saat kala iptal kabul edilir, daha azında reddedilir.
- **FR-42** Sahip ve çalışan, maç başlayana kadar, gerekçe yazarak iptal eder (Kural 6). Telefon rezervasyonunda uygulamadan iade yapılmaz.
- **FR-69** Yönetici her işletmenin rezervasyonlarını görür ve maç başlayana kadar gerekçe yazarak iptal eder; ücretin tamamı iade edilir. Telefon rezervasyonunda uygulamadan iade yapılmaz.
- **FR-43** İptal edilen saat hemen boşalır.
- **FR-44** İade, iptalle aynı anda kaydedilir. Oyuncu iade edilen tutarı ve tarihi görür.

## 8. Puan ve yorum

- **FR-45** Değerlendirme hakkı Kural 7'ye göre belirlenir ve değerlendirme yapmak zorunlu değildir. Değerlendirme puan ve yorumdan oluşur: önce 1-5 arası puan seçilir, sonra en çok 500 karakterlik yorum yazılır. Biri eksikse gönderilemez. Gönderilen değerlendirme değiştirilemez.
- **FR-46** Saha sayfasında ortalama puan, yorum sayısı ve yorumlar görünür. Ortalama puan virgülden sonra tek haneye yuvarlanır; ikinci hane 5 veya büyükse yukarı yuvarlanır (4,65 → 4,7; 4,64 → 4,6). Gösterimde, sıralamada ve puan filtresinde (FR-22) bu yuvarlanmış değer kullanılır. Her yorumun cevapları o yorumun altında, yazanın adı ve tarihle listelenir; işletmenin cevabı ayrıca belirtilir.
- **FR-47** Bir yoruma birden çok cevap yazılabilir. Giriş yapmış her oyuncu her yoruma, işletme sahibi yalnız kendi sahalarına yapılan yorumlara cevap yazar; aynı kişi birden çok cevap yazabilir. Kişi, o yorumdaki son cevabının aynısını yeniden gönderirse ikinci cevap oluşmaz. Cevap en çok 500 karakterdir ve puan içermez. Sahip yorumları ve başkasının cevaplarını silemez. Cevaplar tek seviyelidir: ana yorumun altında sıralanır, bir cevaba ayrıca cevap yazılamaz.

## 9. Oyuncu ilanı

- **FR-48** Kesinleşmiş rezervasyonun sahibi ilan açar. İlanda bir veya daha çok aranan oyuncu satırı bulunur; her satırda sayı, mevki (kaleci, defans, orta saha, forvet, fark etmez), seviye (başlangıç, orta, iyi) ve kişi başı ücret vardır. Bir satırda 1-10 kişi aranır, bir ilanda en çok 5 satır olur. Örnek: 1 kaleci, orta seviye ve 2 forvet, iyi seviye. İlana genel bir not eklenebilir. Saha, tarih ve saat rezervasyondan gelir. Bir rezervasyonun aynı anda tek açık ilanı olur; ilan kapanınca yerine yenisi açılabilir.
- **FR-49** Ücret yalnız bilgidir; uygulama tahsil etmez. Ücret 0 TL olabilir; bu durumda tutar yerine "Ücretsiz" yazar.
- **FR-50** Oyuncular ilanları il/ilçe, tarih, mevki ve seviyeye göre filtreler. Dolmamış satırlarından en az biri filtreye uyan ilan listelenir.
- **FR-51** Oyuncu, ilandaki dolmamış bir satırı seçerek katılma isteği gönderir. Kendi ilanına veya aynı ilana ikinci kez istek gönderemez. Geri çekilmiş, reddedilmiş veya sona ermiş istek de ilk istek sayılır. Oyuncu, cevaplanmamış isteğini istediği an geri çekebilir.
- **FR-52** İlan sahibi isteği kabul veya reddeder. İstekler geliş sırasıyla listelenir, sahip istediğini seçer; hiçbir istek otomatik kabul edilmez. Bir satıra, o satırda aranan sayıdan fazla oyuncu kabul edilemez.
- **FR-53** Kabul edilince ilan sahibi ve o oyuncu birbirinin telefonunu görür; başka kimse göremez. Oyuncu çıkarılınca veya vazgeçince iki taraf da numarayı artık göremez. Bu paylaşım, ilan açılırken ve istek gönderilirken yazılır. İlanı açanın adı soyadı, ilanı gören herkese görünür.
- **FR-54** Kabul edilen oyuncu maça 1 saat kalana kadar vazgeçebilir; satırındaki yer boşalır ve dolduğu için kapanmış ilan yeniden açılır. Son 1 saatte istek gönderen kişiye vazgeçemeyeceği yazılır.
- **FR-72** İlan sahibi, kabul ettiği oyuncuyu maça 1 saat kalana kadar çıkarabilir. İlan dolma dışında bir nedenle kapandıysa çıkaramaz. Oyuncunun satırındaki yer boşalır ve dolduğu için kapanmış ilan yeniden açılır. Çıkarılan oyuncuya bildirim gider; aynı ilana yeniden istek gönderemez.
- **FR-55** İlan; bütün satırları dolunca, sahibi kapatınca, maça 30 dakika kala veya rezervasyon iptal edilince kapanır. Satır veya ilan dolunca bekleyen istekler, bir oyuncu vazgeçince veya çıkarılınca yer boşalabileceği için bekler; diğer kapanmalarda düşer. Maça 30 dakika kala cevaplanmamış bütün istekler düşer ve yeni istek gönderilemez. İlan sahibi kapatınca, sahibi askıya alınınca veya yönetici kaldırınca kabul edilmiş katılımlar ve telefon paylaşımı (FR-53) sürer.
- **FR-73** Oyuncu, açtığı ilanları ve gönderdiği katılma isteklerini durumlarıyla ayrı listelerde görür. Dolmuş ve kapanmış ilanlar ile sonuçlanmış istekler de listelenir.

## 10. Bildirimler

- **FR-56** Her bildirim uygulamadaki Bildirimler ekranına kaydedilir ve telefona da gönderilir. Telefon bildirimi ulaşmasa da kayıt durur.
- **FR-57** Okunmamış bildirim sayısı görünür. Bildirime, uygulamada veya telefon bildiriminde dokununca ilgili ekran açılır ve o bildirim okunmuş sayılır. Bildirimler ekranında hepsi birden de okunmuş yapılabilir. Ekranı açmak tek başına hiçbirini okunmuş yapmaz. Rolü değişen kişi yalnız şimdiki rolünün bildirimlerini görür ve alır; oyuncuya dönünce eski bildirimlerini yeniden görür. Çalışan, işe başlamadan önceki işletme bildirimlerini görmez.
- **FR-58** Şu olaylarda bildirim gönderilir:
  - Oyuncuya: rezervasyonun kesinleşmesi, işletmenin veya yöneticinin iptali, yapılan iade, yorumuna başkasının yazdığı cevap. Kendi yorumuna yazdığı cevap için bildirim gitmez.
  - İlan sahibine: yeni istek, oyuncunun vazgeçmesi
  - İstek gönderene: kabul, ret, kabul edildikten sonra çıkarılma, ilanın iptali. İlanın iptali bildirimi, ilan kapandığı anda isteği şu durumda olanlara gider:

    | İlan nasıl kapandı | Cevap bekleyen | Kabul edilmiş |
    |---|---|---|
    | Rezervasyon iptal edildi (kim iptal ederse etsin) | Alır | Alır |
    | İlan sahibi kapattı | Alır | Almaz |
    | İlan sahibi askıya alındı | Alır | Almaz |
    | Yönetici ilanı kaldırdı | Alır | Almaz |
    | Maça 30 dakika kaldı | Almaz | Almaz |

    Rezervasyon, ilanı daha önce kapanmışken iptal edilirse kabul edilmiş oyuncular bu bildirimi yine alır. Reddedilmiş, geri çekilmiş, vazgeçilmiş veya çıkarılmış isteğin sahibi ve ilan sahibi bu bildirimi almaz.
  - Sahip ve çalışana: uygulamadan yapılan yeni rezervasyon, oyuncunun veya yöneticinin iptali
  - Sahibe: başvuru sonucu, yeni yorum

## 11. Raporlar

- **FR-59** Sahip, seçtiği tarih aralığı ve saha için doluluk oranını görür: dolu saat / kapatılmamış açık saat. Tek saha yerine bütün sahalarını da seçebilir; o zaman sahaların saatleri toplanır. Yalnız başlamış saatler sayılır. Uygulamadan ve telefonla yapılan rezervasyonlar birlikte sayılır. Gün ve saate göre dağılım da gösterilir. Geçmiş günler, o gün geçerli olan çalışma saatleriyle hesaplanır. Rezervasyonu olan saat, çalışma saatleri sonradan değişmiş olsa da açık sayılır. Sahanın yayında olup olmadığına bakılmaz.
- **FR-60** Sahip, FR-59'da seçtiği tarih aralığı ve saha için geliri üç satırda görür: uygulamadan alınan ödemeler (iadeler düşülmüş), telefon rezervasyonları (iptaller hariç, FR-30'da kaydedilen fiyatla) ve toplam. Gelir, ödeme tarihine değil maç tarihine yazılır; yalnız başlamış maçların geliri sayılır.

## 12. Sistem yönetimi

- **FR-61** Yönetici kullanıcıları listeler ve arar, hesabı askıya alır ve yeniden açar. Arama ad soyadda ve e-postada, FR-22'deki ad aramasının kurallarıyla yapılır; yalnız e-posta karşılaştırılırken "I", "i" sayılır. Doğrulanmamış ve pasif hesap da askıya alınabilir. Askıya alınan hesabın oturumu hemen kapanır, mevcut rezervasyonları geçerli kalır. Yönetici hesabı askıya alınamaz ve listede görünmez.
- **FR-75** Yönetici işletmeleri başvuru durumuna göre listeler: bekleyen, onaylı, reddedilen. Onaylı işletmeler işletme adıyla, FR-22'deki ad aramasının kurallarıyla aranır. Yöneticiye bildirim gitmez; bekleyen başvuru ve bekleyen şikâyet sayısını uygulamada görür.
- **FR-70** Sahip askıdayken sahaları oyunculara görünmez, yeni rezervasyon ve telefon rezervasyonu alınmaz, davetleri kabul edilemez. Önceden ayrılmış saat süresi içinde ödenebilir. Çalışanlar yalnız takvimi görür ve rezervasyon iptal eder. Askı kalkınca işletme eski hâline döner.
- **FR-71** Askıya alınan oyuncunun açık ve dolmuş ilanları kapanır; ilanına gelen ve kendisinin gönderdiği cevaplanmamış istekler düşer. Kabul edilmiş katılımlar geçerli kalır.
- **FR-62** Oyuncu her yorumu, cevabı ve ilanı; sahip ve çalışan yalnız kendi işletmesinin sahalarındaki yorum ve cevapları şikâyet edebilir. Şikâyet nedeni listeden seçilir ve zorunludur: hakaret, spam, yanıltıcı bilgi, diğer. En çok 300 karakterlik açıklama isteğe bağlıdır. Aynı kişi aynı içeriği bir kez şikâyet eder. Kişinin göremediği veya yöneticinin kaldırdığı içerik şikâyet edilemez. Kimse kendi yazdığı yorumu, cevabı veya ilanı şikâyet edemez; sahip ve çalışan, işletme adına yazılmış cevabı şikâyet edemez. Yönetici bekleyen ve sonuçlanan şikâyetleri listeler ve içeriğin türüne göre filtreler: yorum, cevap, ilan. Aynı içeriğe gelen her şikâyet ayrı listelenir.
- **FR-63** Yönetici şikâyeti iki yoldan biriyle kapatır ve sonuç kaydedilir; sonuç sonradan değiştirilemez:
  - **İçerik kaldırıldı:** Yorum, cevap veya ilan kaldırılır. Aynı içeriğin bekleyen bütün şikâyetleri bu sonuçla kapanır; yorum kaldırılınca altındaki cevapların bekleyen şikâyetleri de. İlan kaldırılınca kabul edilmiş katılımlar geçerli kalır. Kapanmış ilan da kaldırılabilir; yalnız kapanma nedeni "yönetici kaldırdı" olur, yeni bildirim gitmez.
  - **Şikâyet reddedildi:** İçeriğe dokunulmaz, yalnız o şikâyet kapanır.

  Kaldırılan yorum ve cevap veritabanından silinmez; yalnız yönetici, sonuçlanan şikâyetin ayrıntısında görür. Kaldırılan yorumun puanı ortalamadan çıkar ve altındaki cevaplar da görünmez.

## 13. Genel

- **FR-64** Veri gösteren her ekranın yükleniyor, hata ve boş durumu vardır; hata durumunda yeniden denenebilir.
- **FR-65** Ekranlar 320 dp genişlikteki telefondan tablete kadar taşma olmadan çalışır. Düzen kuralları [arayüz dokümanındadır](05-ui-ux-guidelines.md#ekran-boyutları).
- **FR-74** Uygulamanın açık ve karanlık teması vardır. Kullanıcı temayı telefon ayarı, açık veya karanlık olarak seçer; seçim yapılmadıysa telefon ayarı geçerlidir. Seçim o telefonda saklanır.

## 14. Sonraki sürüme bırakılanlar

- İşletme başvurusuna belge yükleme
- 3D Secure ile ödeme
- Uygulamadan hesap silme

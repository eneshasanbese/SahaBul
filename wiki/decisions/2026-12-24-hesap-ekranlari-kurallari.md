---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [arayuz, hesap]
kaynak:
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Hesap ekranlarının kuralları

> Parola sıfırlama üç adım; ad, telefon ve parola ayrı pencerelerde değişir; hatalar alan bazında gösterilir.

## Karar
Ayrıntı [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 5. bölümünde, kurallar [FR-05 ve FR-08](../../docs/02-functional-requirements.md)'de.

- **Parola sıfırlama:** e-posta → kodu doğrula → yeni parola. Yeni parola kaydedilirken backend kodu yeniden kontrol eder.
- **Hesabım:** "Adı değiştir" ve "Telefonu değiştir" ayrı pencerelerdir. Telefon kodla doğrulanmaz; başka hesapta kayıtlıysa "Bu telefon numarası başka bir hesapta kayıtlı." yazar. Parola değiştirirken önce mevcut parola istenir.
- **Giriş hatası:** E-posta ve parola alanı birlikte kırmızı olur, mesaj tektir.
- **Kayıt hatası:** Yalnız kayıtlı olan alan kırmızı olur; ikisi de kayıtlıysa ikisi birden. Backend iki hatayı tek cevapta döndürür.
- **Açılış:** Yalnız "SahaBul" ve yükleniyor işareti; "Sunucu hazırlanıyor" yazısı yok.

## Bağlam
Kullanıcı çizimleri inceleyip düzeltti. Parola sıfırlamanın ikinci adımında kod ve yeni parola birlikteydi; kullanıcı kodun önce ayrı doğrulanmasını istedi. Agent "Ad ve telefonu değiştir" adlı tek pencere çizmişti, kullanıcı ikiye ayırdı.

## Gerekçe
- Kullanıcı kodun yanlış olduğunu parola yazmadan öğrenir.
- Mevcut parola, açık bırakılmış telefonda parolanın başkasınca değiştirilmesini önler.
- İki kayıt hatasının birlikte gösterilmesi, düzeltilen alandan sonra yeni bir hataya takılmayı önler. Seçimi kullanıcı agent'a bıraktı.

## Vazgeçilen seçenekler
- **İki adımlı sıfırlama**, **tek ad-telefon penceresi**, **yalnız parola alanının kırmızı olması**, **açılışta bekleme açıklaması**.

## Sonuçlar
- Agent iki ayrıntıyı çizimsiz ekledi ve bildirdi: kod 3. adımda geçersizleşirse 2. adıma dönülür; sahip ve çalışanın boş bildirim yazısında ilan geçmez.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-24-arayuz-parca-parca-cizimle]] — kuralların çıktığı çizim ve onay süreci
- [[2026-12-23-tamamlanmamis-kayit]] — parola sıfırlamanın önceki kuralları
- [[2026-12-20-telefon-ve-vergi-numarasi-benzersiz]] — telefon hatasının kaynağı
- [[2026-12-26-ekranlar-arasi-gecisler]] — kayıt ve parola sıfırlamadan sonra açılan ekran
- [[2026-12-26-davet-ekrani-iki-adim]] — kodu önce doğrulayan davet ekranı
- [[2026-12-26-giris-engeli-yazilari]] — giriş engellenince yazılanlar
- [[2026-12-26-hesap-ve-oturum-ayrintilari]] — kod, parola ve çıkışın sonradan eklenen kuralları
- [[acik-kararlar]] — davet kodunda açık kalan soru

## Kaynaklar
- Oturum `2fe311e0-54ae-48cc-8552-e1eefb569728`, 2026-12-24 14:59 — üç adımlı sıfırlama
- Aynı oturum, 2026-12-24 15:24 — ayrı pencereler, doğrulamasız telefon, mevcut parola
- Aynı oturum, 2026-12-24 15:33 — açılış ve giriş/kayıt hataları

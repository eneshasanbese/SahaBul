---
tur: ders
durum: aktif
guncelleme: 2027-01-02
tags: [mobil, yayinlama, sunum]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
---

# İnternet varken çıkan bağlantı hatası Wi-Fi'ın adres sorgusundan olabilir

> Sunumda mobil veri kullanılır ve backend birkaç dakika önce uyandırılır.

## Belirti
- Kullanıcı 4. turda giriş yaparken internet varken "Bağlantı kurulamadı" gördü; yeniden deneyince girdi.
- 2 Ocak'ta bilgisayardan canlıya giden altı istek de bir ara cevapsız kaldı, hemen sonra hepsi geçti.

## Kök neden
En olası neden, Wi-Fi'ın DNS sunucusunun adres sorgusuna zaman zaman cevap vermemesi. İlk olaydan sonra bilgisayardan bakılınca dört istek backend'e ulaşmadan düştü, sonraki 12'si geçti; DNS sorgularının çoğu en az bir kez zaman aşımına uğradı. Telefondaki hata anında kayıt alınmadığı için kesin değildir. İkinci olayın nedeni aranmadı.

## Çözüm
Yeniden denemek yetti. Uygulama doğru hatayı gösterdi, kod değişmedi.

## Önlem
- Sunumda mobil veri kullanılır.
- Uygulama birkaç dakika önce açılıp uyuyan backend uyandırılır.

## Bağlantılar
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — backend'in uyuma süresi
- [[acik-kararlar]] — sunum günü yapılacaklar

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2027-01-01 10:56 ve 10:59 — kullanıcının gördüğü hata ve inceleme
- Aynı oturum, 2027-01-02 11:08 — cevapsız kalan altı istek

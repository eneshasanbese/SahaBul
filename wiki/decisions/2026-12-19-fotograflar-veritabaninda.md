---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [fotograf, veritabani, backend, mobil]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Fotoğraflar veritabanında durur, yeni dış servis eklenmez

> Saha fotoğrafları PostgreSQL'de saklanır; proje için yeni bir dış servis açılmaz.

## Karar
- Fotoğraflar PostgreSQL'de ayrı bir tabloda durur.
- Mimaride sayılan servisler dışında dış servis kullanılmaz.
- Fotoğraflar yalnız ekranda görünecekleri zaman indirilir; listeler `ListView.builder` ile yazılır.

Güncel hâli: [teknik mimari](../../docs/03-technical-architecture.md), 2. ve 9. bölüm.

## Bağlam
Render'ın ücretsiz diski kalıcı olmadığı için fotoğraflara ayrı bir yer gerekiyordu. Agent Cloudinary'yi önerdi. Kullanıcı çok fazla dış servis kullanıldığını söyleyip projenin amacından çıkılmamasını istedi. Agent bunun üzerine veritabanını önerdi; kullanıcı itiraz etmedi ve mimari dokümanını onaylarken görünen fotoğrafın indirilmesi kuralını kendisi ekledi.

## Gerekçe
- Yeni hesap ve anahtar gerekmez.
- Agent'ın tahminine göre 100 sahanın fotoğrafı yaklaşık 150 MB tutar; Neon'un sınırı 1 GB'tır.

## Vazgeçilen seçenekler
- **Cloudinary:** Görseli adres üzerinden küçültür, ama yeni bir dış servistir.
- **Supabase Storage:** Yeni bir dış servistir; az kullanılan proje yaklaşık bir hafta sonra duraklatılır.

## Sonuçlar
- Kotayı korumak için uygulama fotoğrafı göndermeden küçültür, backend listeler için küçük kopya üretir, telefon indirdiğini önbellekte tutar.
- Aynı istek ödeme kararını da etkiledi: [[2026-12-19-kendi-test-odeme-modulumuz]].

## Bağlantılar
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — geçici disk ve depolama sınırı
- [[2026-12-19-kendi-test-odeme-modulumuz]] — dış servisi azaltan diğer karar
- [[2026-12-26-isletme-saha-ve-takvim-ayrintilari]] — kapak sırası ve çekim yerinin silinmesi
- [[2026-12-27-isletme-ve-saha-ekranlari-ayrintilari]] — yüklemeden önce JPEG'e çevirme

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-19 10:24 — seçenekler
- Aynı oturum, 10:27 — kullanıcının dış servis itirazı ve yeni öneri
- Aynı oturum, 11:35 — görünen fotoğrafın indirilmesi ve dokümanın onayı
- [Render ücretsiz plan](https://render.com/docs/free), [Neon planları](https://neon.com/docs/introduction/plans), [Cloudinary planları](https://cloudinary.com/documentation/billing_and_plans), [Supabase duraklatma](https://supabase.com/kb/faqs/platform/free-project-pausing)

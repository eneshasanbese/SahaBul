---
tur: karar
durum: arsiv
guncelleme: 2026-12-19
tags: [yetki, oturum]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Çalışanı işletme sahibi e-postayla davet eder

> Çalışan gelen kodla hesabını açar ve parolasını kendi belirler.

**Arşiv (2026-12-19):** Davet ve parolayı çalışanın belirlemesi geçerli. Oyuncu hesabı olan kişi artık ikinci hesap açmaz, rolü değişir; davet kontenjanlıdır. Yerine geçen: [[2026-12-19-calisan-daveti-ve-rol-degisimi]].

## Karar
Hesap davetle açılır. Çalışan tek işletmeye bağlıdır; sahip çıkarınca erişimi hemen kesilir. Kuralın güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-13 ve FR-14.

## Bağlam
Çalışan rolü belliydi, hesabının nasıl açılacağı belli değildi.

## Gerekçe
- Parolayı sahip hiç bilmez, işlemi kimin yaptığı net kalır.
- Kayıt için kurulan kod sistemi yeniden kullanılır.

## Vazgeçilen seçenekler
- **Hesabı sahibin geçici parolayla açması:** Parolayı bir süre iki kişi bilirdi.
- **Çalışanın oyuncu gibi kaydolup eklenmesi:** Bir hesap iki rol taşırdı, yetki testleri artardı.

## Sonuçlar
- Her hesabın tek rolü vardır. Çalışan oyuncu olarak da kullanmak isterse ayrı e-postayla ikinci hesap açar.

## Bağlantılar
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]] — yerine geçen karar
- [[2026-12-19-veritabaninda-oturum-kaydi]] — çıkarılan çalışanın erişiminin hemen kesilmesi
- [[2026-12-18-roller-ve-isletme-onayi]] — çalışan rolünün gerekçesi
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]] — kullanılan kod yöntemi

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:51 — kullanıcının seçimi
- Aynı oturum, 22:52 — tek rol kuralının taslakla onaylanması

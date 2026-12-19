---
tur: kaynak
durum: tamamlandi
guncelleme: 2026-12-19
tags: [pdd, yetki, oturum]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
oturum: 274d4dea-2e1d-409d-840c-d1e282c2a0c3
ajan: claude-code
---

# Yetkilendirme dokümanı oturumu

> Rollerin, hesap durumlarının ve sahipliğe bağlı yetkilerin açık konuları kapatıldı, yetki tablosu yazıldı.

## Amaç
`docs/06-authentication-authorization.md` dosyasını kullanıcıyla birlikte yazmak; kullanıcı onaylamadan dosyaya dokunmamak.

## Ne yapıldı
- Kullanıcının dört açık konusu ve agent'ın bulduğu eksikler tek tek, seçenekli ve önerili soruldu.
- [Yetkilendirme dokümanı](../../../docs/06-authentication-authorization.md) yazıldı. Henüz kod olmadığı için kabul kriterleri çalıştırılmadı.
- [Gereksinimlere](../../../docs/02-functional-requirements.md) FR-66 – FR-71 eklendi, ilgili maddeler güncellendi. Eski numaralar kaymasın diye yeniler sondan devam eder, ilgili bölümde durur.
- Proje tanımında yönetici rolü ve Kural 6, mimaride oturumun kapandığı durumlar güncellendi.
- Ham kayıt oturum sürerken alındı; dokümanların onaylanmasına kadar olan kısmı içerir.

## Önemli prompt'lar ve sonuçları
| İstenen | Çıkan | Yapılan düzeltme |
|---|---|---|
| Açık konuların tek tek, seçenekli ve önerili sorulması | On iki soru | Çalışan davetinde kullanıcı kendi kuralını yazdı |
| Davet edilen oyuncunun rolünün değişmesi, kontenjanlı davet | FR-13 ve FR-14 değişti, FR-66 ve FR-67 eklendi | Önceki davet kararı arşivlendi |
| Pasif hesabın yeniden kaydolabilmesi | FR-01'e istisna, iki kabul kriteri | Taslakta bu durum yazmıyordu |
| "Girişsiz" sütununun yanıltıcı bulunması | Sütun açıklaması ve "Oturum kapalıyken" değeri | Tablo, oyuncu parolasını sıfırlayamaz gibi okunuyordu |
| Son yeri kimin aldığının açık yazılması | Backend'in ilk işlediği istek kabul edilir | "Yalnız biri" ifadesi bırakıldı |
| Telefon biçimi | FR-01 ve FR-11'e biçim kuralları | İşletme telefonuna sonradan tür seçimi eklendi |

## Kararlar
- [[2026-12-19-calisan-daveti-ve-rol-degisimi]]
- [[2026-12-19-yonetici-rezervasyon-iptali]]
- [[2026-12-19-tek-yonetici-hesabi]]
- [[2026-12-19-askiya-almanin-etkileri]]
- [[2026-12-19-onay-oncesi-ve-sonrasi-sahip]]
- [[2026-12-19-saha-ve-sikayet-yetkileri]]
- [[2026-12-19-telefon-bicimi]]

Yetki tablosu, 401/403/404 ayrımı ve sahip, çalışan ve yöneticinin müşteri adı ile telefonunu görmesi taslakla birlikte onaylandı; yalnız yetkilendirme dokümanındadır.

## Sorunlar
Yok.

## Açık konular
Yeni açık konu yok.

## Bağlantılar
- [[2026-12-19-mimari-dokumani-oturumu]] — oturum yönteminin kararlaştırıldığı önceki oturum
- [[2026-12-18-islevsel-gereksinimler-oturumu]] — güncellenen gereksinimlerin ilk yazımı

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 12:14 – 13:50

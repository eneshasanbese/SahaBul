# Prompt Şablonu

`docs/prompts/` altındaki bütün `NN-<konu>.md` dosyaları bu şablonla yazılır.

- Bölümlerin adı ve sırası değişmez. İlgisiz bölüme "Yok" yazılır.
- Ana dokümanlardaki (`docs/01`–`06`) kural prompt'a kopyalanmaz; numarası veya bölümü yazılır. Örnek: "Saati FR-28'e göre ayır", "`docs/04` 6.1'deki tabloyu kur".
- `<…>` içindeki açıklamalar silinip yerine gerçek bilgi yazılır.

```markdown
# [NN] <Konu>

## 1. Amaç ve kapsam

- **Hedef:** <bitince ne çalışıyor olacak>
- **Karşılanan gereksinimler:** <FR-NN, FR-NN>
- **Kapsam dışı:** <bu prompt'ta yapılmayan iş ve onu yapan prompt>

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** <`docs/prompts/00-project-setup.md`, …>
- **Diğer modüllerden kullandıkları:** <modül → sınıf, tablo, adres veya bileşen>
- **Diğer modüllere verdikleri:** <modül → sınıf, tablo, adres veya bileşen>

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | <FR-NN – FR-NN> |
| [docs/04](../04-database-design.md) | <bölüm numarası ve tablo adı> |
| [docs/05](../05-ui-ux-guidelines.md) | <ekran numarası ve adı> |

## 4. Dosyalar

| Yol | Durum | İçerik |
|---|---|---|
| <depo kökünden tam yol> | <yeni / değişecek> | <ne içerir> |

## 5. Teknik sözleşme

- **Paketler:** <ad ve sabit sürüm>
- **Ortam değişkenleri:** <yalnız adı ve nasıl elde edileceği>
- **Migration:** <dosya adı ve kurduğu tablolar>

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| <GET /api/…> | <roller veya girişsiz> | <HTTP kodu> | <HTTP kodu ve `ERROR_CODE`> |

<Her adres için örnek istek ve cevap JSON'u>

## 6. Adımlar

1. <yapılacak iş>
   - Kontrol: <adımın bittiğini gösteren komut veya işlem → beklenen sonuç>

## 7. Uç durumlar

- <bu işe özgü durum → beklenen davranış>

## 8. Sınırlar

- <yapılmayacak iş>
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] <komut veya işlem> → <beklenen sonuç> (FR-NN)
- [ ] <yetkisiz rolle aynı istek> → <beklenen hata kodu> (FR-10)

## 10. Çıktılar

- <teslim edilecek, çalışan parça>
```

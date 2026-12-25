---
tur: ders
durum: tamamlandi
guncelleme: 2026-12-25
tags: [calisma-duzeni, dokuman]
kaynak:
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.jsonl
---

# Başka yerde yazılan doküman depoya alınınca iş biter

> Claude uygulamasında yazdırılan doküman depoya kendiliğinden gelmez; dosyalar karşılaştırılıp `docs/`'a alınmadan iş bitmiş sayılmaz.

## Belirti
Kullanıcı 3. parçayı Claude uygulamasında dokümana yazdırdı ve projeye işlenip işlenmediğini sordu. Depoda 3. parça yoktu; güncel dört doküman İndirilenler klasöründeydi.

## Kök neden
Dosyalar depo klasörünün dışında yazılmıştı. O oturumun kaydı da bu bilgisayarda yok; kararların kime ait olduğu dosyalardan anlaşılmıyordu.

## Çözüm
İndirilen dosyalar depodakilerle karşılaştırıldı. Depodaki son sürümün üzerine yazıldıkları ve depoda bekleyen değişiklik olmadığı görülünce olduğu gibi alındı. Dosyalarda yazan altı karar listelendi; kullanıcı kendisinin verdiğini doğruladı.

## Önlem
- Dokümana yazma işi depo klasöründe açılan oturumda yapılır. Başka yerde yapıldıysa dosyalar aynı gün depoya alınır.
- Almadan önce iki sürüm karşılaştırılır; depoda daha yeni bir değişiklik varsa üzerine yazılmaz, birleştirilir.
- Değişen bütün dokümanlar birlikte alınır; 3. parçada yalnız `docs/05` değil, `docs/02`, `docs/04` ve `docs/06` da değişmişti.
- Oturum kaydı yoksa kararlar kullanıcıya tek tek doğrulatılır.

## Bağlantılar
- [[2026-12-24-arayuz-parca-parca-cizimle]] — dokümana yazmanın bağlı olduğu süreç
- [[dokuman-tutarlilik-kontrolu]] — alınan dokümanların kontrolü
- [[2026-12-25-oyuncu-ekranlari-oturumu]] — dersin çıktığı oturum

## Kaynaklar
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-25 20:28 — kullanıcının sorusu
- Aynı oturum, 2026-12-25 20:33 – 20:34 — karşılaştırma, kopyalama ve kontroller
- Aynı oturum, 2026-12-25 20:37 — kararların doğrulanması

# [03] Yayınlama

## 1. Amaç ve kapsam

- **Hedef:** Backend internetteki bir adresten çalışır, Neon'daki PostgreSQL'e bağlanır ve 24 tabloyu orada kurar. `main` dalına gönderilen her backend değişikliği önce testlerden geçer; testler geçerse kendiliğinden yayınlanır, geçmezse yayınlanmaz.
- **Karşılanan gereksinimler:** Yok. Dersin "online çalışan gerçek backend" şartını karşılar.
- **Kapsam dışı:**
  - Brevo ve ilk yönetici değişkenleri → 06, Firebase değişkeni → 08
  - Mobil uygulamanın bu adrese bağlanması → 04
  - Android kurulum dosyası → 39

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `docs/prompts/01-database-schema.md`, `docs/prompts/02-backend-foundation.md`. Kod GitHub'daki depoda olmalı.
- **Diğer modüllerden kullandıkları:** 00 → `/api/health`, `application.properties`; 01 → Flyway dosyaları
- **Diğer modüllere verdikleri:**
  - 04 ve sonraki ekran prompt'ları → `API_BASE_URL` olarak kullanılan yayın adresi
  - 06 ve 08 → kendi değişkenlerini ekleyecekleri Render servisi
  - Sonraki bütün backend prompt'ları → testlerini kendiliğinden koşan pipeline

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/03](../03-technical-architecture.md) | 11. Ayarlar, 12. Yerelde çalıştırma ve yayınlama |

## 4. Dosyalar

| Yol | Durum | İçerik |
|---|---|---|
| `backend/Dockerfile` | yeni | 5. bölümdeki içerik, birebir |
| `backend/.dockerignore` | yeni | 5. bölümdeki içerik, birebir |
| `.github/workflows/pipeline.yml` | yeni | Testler ve yayın, sırayla (GitHub Actions) |
| `.github/scripts/deploy.sh` | yeni | Render'da yayını başlatır, sonucunu bekler |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Migration:** Yok; 01'deki dosyalar Neon'da backend açılırken uygulanır.
- **API:** Yeni adres yok.

### `Dockerfile`

```dockerfile
FROM eclipse-temurin:21-jdk AS build
WORKDIR /src
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN sh mvnw -B -q dependency:go-offline
COPY src/ src/
RUN sh mvnw -B -q -DskipTests package \
    && java -Djarmode=tools -jar target/backend-*.jar extract --destination /app

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/ ./
RUN mv backend-*.jar backend.jar
# Sınıf arşivi: uygulama bir kez veritabanısız açılıp kapanır, yüklenen sınıflar app.jsa'ya yazılır.
RUN java -XX:ArchiveClassesAtExit=app.jsa -Dspring.context.exit=onRefresh \
    -Dspring.flyway.enabled=false -Dspring.jpa.hibernate.ddl-auto=none \
    -Dspring.jpa.properties.hibernate.boot.allow_jdbc_metadata_access=false \
    -Dspring.jpa.database-platform=org.hibernate.dialect.PostgreSQLDialect \
    -DDATABASE_URL=jdbc:postgresql://localhost/none -DDATABASE_USERNAME=none -DDATABASE_PASSWORD=none \
    -jar backend.jar
USER 1000
ENTRYPOINT ["java", "-XX:SharedArchiveFile=app.jsa", "-XX:+UseSerialGC", "-XX:TieredStopAtLevel=1", "-XX:MaxRAMPercentage=50", "-Xss512k", "-jar", "backend.jar"]
```

| Ayar | Neden |
|---|---|
| Sınıf arşivi (`app.jsa`) ve `TieredStopAtLevel=1` | Render'ın ücretsiz planı 0,1 işlemci verir. Bu sınırla yapılan denemede açılış bunlarla 51, bunlarsız 136 saniye sürdü |
| `MaxRAMPercentage=50`, `UseSerialGC`, `Xss512k` | Backend 512 MB belleğe sığar; denemede açılıştan sonra 192 MB kullandı |
| `USER 1000` | Uygulama yönetici yetkisiyle çalışmaz |

### `.dockerignore`

```text
*
!.mvn/
!mvnw
!pom.xml
!src/
```

Yalnız gereken dosyalar imaja girer; `.env` hiçbir zaman girmez.

### Neon

| Ayar | Değer |
|---|---|
| Plan | Free |
| Postgres sürümü | 18 |
| Bölge | AWS Europe (Frankfurt) |
| Bağlantı | Havuzsuz: "Connection pooling" kapalı, sunucu adında `-pooler` yok |

### Render

| Ayar | Değer |
|---|---|
| Servis türü | Web Service, GitHub deposundan |
| Dil | Docker |
| Dal | `main` |
| Bölge | Frankfurt |
| Kök klasör (Root Directory) | `backend` |
| Plan | Free |
| Sağlık kontrolü adresi (Health Check Path) | `/api/health` |
| Otomatik yayın (Auto-Deploy) | Kapalı (Off); yayını yalnız pipeline başlatır |

### Pipeline

`main` dalına `backend/` veya `.github/` içinde bir değişiklik gönderilince başlar; Actions sekmesinden elle de başlatılabilir (`workflow_dispatch`). Aynı anda tek pipeline çalışır, süren yayın yarıda kesilmez.

| Sıra | Aşama | Ne yapar |
|---|---|---|
| 1 | Birim testleri | `./mvnw -B test -DexcludedGroups=integration` |
| 2 | Integration testleri | `./mvnw -B test -Dgroups=integration`; PostgreSQL'i Testcontainers açar |
| 3 | Yayın | `.github/scripts/deploy.sh`; yalnız `main` dalında |

- Her aşama ayrı `job`'dır ve `needs` ile öncekine bağlıdır; biri düşerse sonrakiler başlamaz.
- Testler JDK 21 ile (`temurin`) koşar. Test raporu (`target/surefire-reports/`) test düşse de saklanır.
- **`deploy.sh`:** `POST https://api.render.com/v1/services/<servis>/deploys` isteğine `commitId` olarak testleri geçen commit'i yazar. Sonra `GET …/deploys/<yayın>` ile durumu 10 saniyede bir, en çok 30 dakika sorar.
  - `live` → `<adres>/api/health` cevabında `UP` arar
  - `build_failed`, `update_failed`, `pre_deploy_failed`, `canceled`, `deactivated`, süre dolması veya eksik ayar → nedenini yazar, hata koduyla biter

GitHub deposunda (Settings → Secrets and variables → Actions) üç değer girilir:

| Ad | Türü | Değer |
|---|---|---|
| `RENDER_API_KEY` | Secret | Render hesap ayarlarında üretilen, yalnız **Deploys: Run** izni olan anahtar |
| `RENDER_SERVICE_ID` | Variable | Servisin `srv-` ile başlayan numarası; Render'daki sayfa adresinde yazar |
| `BACKEND_URL` | Variable | Yayın adresi, sonunda `/` olmadan |

### Ortam değişkenleri

Render panelinde üç değişken girilir. `PORT` girilmez; Render kendisi verir.

| Ad | Değer |
|---|---|
| `DATABASE_URL` | Neon'daki sunucu ve veritabanı adıyla, docs/03'ün 11. bölümündeki biçimde |
| `DATABASE_USERNAME` | Neon'daki kullanıcı |
| `DATABASE_PASSWORD` | Neon'daki parola |

## 6. Adımlar

1–3. adımları yapay zekâ, 4–7. adımları proje sahibi yapar; hesap açma, push ve gizli değerlerin girilmesi yapay zekâya bırakılmaz. Yapay zekâ bu adımlarda kişiyi yönlendirir ve bitince 8. adımla devam eder.

1. `Dockerfile` ve `.dockerignore` dosyalarını yaz.
   - Kontrol: `backend/` içinde `docker build -t sahabul-backend .` → hatasız biter
2. İmajı yerel veritabanıyla dene (`docker compose up -d --wait` çalışıyor olmalı):

   ```bash
   docker run --rm --name sahabul-backend --add-host=host.docker.internal:host-gateway \
     --env-file .env -e DATABASE_URL=jdbc:postgresql://host.docker.internal:5433/sahabul \
     -e PORT=10000 -p 10000:10000 -m 512m --cpus 0.1 sahabul-backend
   ```

   - Kontrol: `curl http://localhost:10000/api/health` → `{"status":"UP"}`
3. `pipeline.yml` ve `deploy.sh` dosyalarını yaz.
   - Kontrol: `backend/` içinde iki test komutu da geçer; `deploy.sh`, `RENDER_API_KEY` tanımsızken hata verir
4. Kodu `main` dalına gönder.
   - Kontrol: GitHub'da `backend/Dockerfile` görünür, `backend/.env` görünmez. Pipeline'da iki test aşaması geçer; yayın aşaması, Render değerleri henüz girilmediği için düşer
5. Neon'da hesap ve 5. bölümdeki ayarlarla `sahabul` projesini aç. "Connect" penceresinden havuzsuz bağlantının sunucu, veritabanı, kullanıcı ve parolasını al.
   - Kontrol: Neon'un SQL Editor'ünde `SELECT version();` → PostgreSQL 18
6. Render'da hesap ve 5. bölümdeki ayarlarla servisi aç, üç değişkeni gir. İlk yayını Render, servis açılınca kendisi başlatır.
   - Kontrol: Yayın "Live" olur; logda "Successfully applied 8 migrations" ve "Started SahabulApplication" yazar
7. Render anahtarını üret, üç değeri GitHub'a gir ve pipeline'ı Actions sekmesinden başlat.
   - Kontrol: Üç aşama da geçer
8. Yayın adresinde 9. bölümdeki kontrolleri yap.
   - Kontrol: Hepsi geçer

## 7. Uç durumlar

- **Render kart isterse:** Kart bilgisi girmeden dur ve proje sahibine sor.
- **Neon'un verdiği adres:** `postgresql://kullanıcı:parola@sunucu/…` biçimindedir ve backend'de çalışmaz. Başına `jdbc:` eklemek yetmez; kullanıcı ve parola adresten çıkarılıp kendi değişkenlerine yazılır.
- **Sınıf arşivi adımı:** Bu adımda veritabanı yoktur. Açılışta veritabanına giden veya ayar isteyen bir sınıf eklenirse imaj derlemesi burada durur; o sınıfı ekleyen prompt bu adımı da çalışır tutar.
- **Derlemede gizli değer:** Render, ortam değişkenlerini imaj derlemesine de verir. `Dockerfile`'a gizli değer için `ARG` veya `ENV` yazılmaz; yazılırsa değer imajın içinde kalır.
- **Yayın başarısız olursa:** Render eski sürümü çalıştırmaya devam eder, pipeline'ın yayın aşaması düşer. İlk yayında eski sürüm olmadığı için adres cevap vermez; nedeni logdadır.
- **Uykudan uyanma:** İlk istek, backend açılana kadar bekler. Cevap olarak JSON yerine Render'ın HTML bekleme sayfası gelirse bu mobil uygulamayı etkiler; dur ve sor.
- **Ücretsiz sınırlar:** Neon ayda 100 CU-saat, 1 GB depolama ve 5 GB veri aktarımı; Render ayda 750 saat verir. Sınır dolunca servis sonraki aya kadar durur.

## 8. Sınırlar

- Pipeline'ı geçirmek için test silinmez, kapatılmaz veya gevşetilmez.
- Pipeline yayındaki veritabanına bağlanmaz; Neon bilgileri GitHub'a girilmez.
- Backend'i uyanık tutan zamanlanmış istek veya dış servis kurulmaz.
- Neon'da elle tablo veya veri oluşturulmaz; şemayı yalnız Flyway kurar.
- Bağlantı bilgisi ve parola depoya, dokümana, loga veya yapay zekâ sohbetine yazılmaz.
- Ücretli plan, kendi alan adı veya ek servis (Redis, disk) eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

`<adres>`, Render'ın verdiği `https://….onrender.com` adresidir.

- [ ] Yerelde 0,1 işlemci ve 512 MB bellekle imaj 90 saniyeden kısa sürede açılır
- [ ] `docker run --rm --entrypoint ls sahabul-backend -A /app` → yalnız `app.jsa`, `backend.jar` ve `lib`
- [ ] `curl -i <adres>/api/health` → 200, `{"status":"UP"}`
- [ ] `curl -i <adres>/api/unknown` → 401 ve `"code":"UNAUTHENTICATED"`
- [ ] Neon'un SQL Editor'ünde aşağıdaki sorgular beklenen sonucu verir (FR-22):

| Sorgu | Sonuç |
|---|---|
| `SELECT (SELECT count(*) FROM provinces), (SELECT count(*) FROM districts);` | 81 ve 973 |
| `SELECT string_agg(name, ', ' ORDER BY name) FROM provinces WHERE name IN ('İzmir', 'Isparta', 'Iğdır', 'İstanbul', 'Hatay', 'Kars');` | Hatay, Iğdır, Isparta, İstanbul, İzmir, Kars |
| `SELECT string_agg(name, ', ' ORDER BY name) FROM districts WHERE position('ılg' in lower(name)) > 0;` | Ilgaz, Ilgın |

- [ ] En az 20 dakika istek gönderilmedikten sonra `curl -w '\n%{time_total}\n' <adres>/api/health` → 3 dakikadan kısa sürede 200 ve `{"status":"UP"}`
- [ ] `backend/` ve `.github/` dışında bir dosya değiştirip göndermek pipeline'ı başlatmaz; `backend/` içindeki değişiklik başlatır ve sonunda yayınlanır
- [ ] Bir test düşünce sonraki aşamalar başlamaz ve yayındaki sürüm değişmez
- [ ] Depoda Neon sunucu adı, kullanıcısı, parolası veya Render anahtarı yoktur

## 10. Çıktılar

- `backend/Dockerfile` ve `backend/.dockerignore`
- `.github/workflows/pipeline.yml` ve `.github/scripts/deploy.sh`
- Çalışan yayın adresi ve Neon'da kurulu şema
- `main` dalından, yalnız testler geçince otomatik yayın

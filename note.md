# Customer Orders Data Mart with dbt — Project Notes

## 1. Layihənin məqsədi
Layihənin əsas məqsədi Jaffle Shop datasetindən istifadə edərək dbt vasitəsilə məlumatların transformasiyası, modelləşdirilməsi, test edilməsi və dokumentasiyasını həyata keçirmək idi.
Layihədə dbt Core, DuckDB, SQL, VS Code və Power BI-dan istifadə etdim.
## 2. Layihənin qurulması və məlumatların yüklənilməsi
İlk olaraq virtual environment yaratdım, dbt Core və DuckDB adapterini quraşdırdım. DuckDB seçməyimin səbəbi ayrıca serverə ehtiyac olmadan lokal mühitdə işləmək imkanı idi.
Daha sonra dbt layihəsini yaradaraq məlumat bazası ilə bağlantını qurdum.
İstifadə etdiyim məlumat faylları:
- raw_customers.csv
- raw_orders.csv
- raw_payments.csv

Faylları seeds qovluğuna yerləşdirdim və `dbt seed` əmri vasitəsilə məlumat bazasına yüklədim. `sources.yml` faylında isə istifadə edəcəyim məlumat mənbələrini müəyyən etdim.
## 3. Staging modellərinin yaradılması
Xam məlumatları analizə hazırlamaq üçün üç staging modeli yaratdım:
- stg_customers
- stg_orders
- stg_payments

Bu modellərdə sütun adlarını standartlaşdırdım, məlumat tiplərini uyğunlaşdırdım və lazım olan təmizləmə əməliyyatlarını apardım.
Staging modellərində JOIN və aggregation əməliyyatlarından istifadə etmədim. Hər model öz məlumat mənbəyinin sətir səviyyəsini qoruyur.
Xam məlumat mənbələrinə müraciət etmək üçün `source()` funksiyasından istifadə etdim.
## 4. Marts modellərinin yaradılması
Staging mərhələsindən sonra analiz üçün iki əsas model yaratdım.
### fct_orders
Bu modeli hər sifarişə bir sətrin uyğun gəlməsi prinsipi ilə hazırladım.
Bir sifarişə bir neçə ödəniş aid ola bildiyi üçün əvvəlcə ödənişləri `order_id` üzrə qruplaşdıraraq ümumi məbləği hesabladım. Daha sonra nəticəni sifariş məlumatları ilə birləşdirdim.
Ödənişləri əvvəlcədən qruplaşdırmaqla sifarişlərin təkrarlanmasının və fan-out probleminin qarşısını aldım.
### dim_customers
Müştəri məlumatlarını `fct_orders` modeli ilə birləşdirərək hər müştəri üzrə aşağıdakı göstəriciləri hesabladım:
- İlk sifariş tarixi
- Son sifariş tarixi
- Ümumi sifariş sayı
- Lifetime value

LEFT JOIN istifadə etməklə sifariş etməyən müştərilərin də modeldə qalmasını təmin etdim.
Modellər arasında əlaqə yaratmaq üçün `ref()` funksiyasından istifadə etdim.
## 5. Materialization Strategy
Staging modellərini view, marts modellərini isə ilkin olaraq table formasında yaratdım.
Staging modellərində sadə transformasiyalar aparıldığı üçün onları ayrıca fiziki cədvəl kimi saxlamağa ehtiyac yox idi.
Marts modellərində JOIN və aggregation əməliyyatları olduğu üçün table istifadəsi analiz zamanı həmin hesablamaların hər dəfə yenidən aparılmasının qarşısını alır.
Bonus mərhələsində `fct_orders` modelini incremental modelə çevirdim.
## 6. Məlumat keyfiyyətinin yoxlanılması
Modellərin düzgünlüyünü yoxlamaq üçün `schema.yml` fayllarında aşağıdakı testləri əlavə etdim:
- unique
- not_null
- relationships
- accepted_values

Bu testlər vasitəsilə identifikatorların təkrarlanmasını, boş dəyərləri, modellər arasındakı əlaqələri və sifariş statuslarının düzgünlüyünü yoxladım.
Hazır testlərdən əlavə `assert_fct_orders_amount_matches_payments.sql` adlı custom test yaratdım.
Bu testdə hər sifariş üzrə `stg_payments` modelindən hesablanan ümumi ödəniş məbləğini `fct_orders` modelindəki məbləğlə müqayisə etdim.
Testin sıfır sətir qaytarması məbləğlər arasında uyğunsuzluq olmadığını göstərdi.
## 7. Reconciliation və nəticələrin yoxlanılması
Transformasiya zamanı ümumi ödəniş məbləğinin dəyişmədiyini yoxlamaq üçün xam ödəniş məlumatları ilə `fct_orders` modelini müqayisə etdim.

| Göstərici | Nəticə |
|---|---:|
| Raw payment amount | 167,200 sent |
| Mart payment amount | 167,200 sent |
| Difference | 0 |
| Reconciliation status | MATCH |
| Total orders | 99 |
| Unique orders | 99 |

Nəticələr ümumi ödəniş məbləğinin dəyişmədiyini və sifarişlərin təkrarlanmadığını göstərdi.
## 8. Documentation və Lineage Graph
Bütün modellər və sütunlar üçün `schema.yml` fayllarında description əlavə etdim.
Daha sonra `dbt docs generate` və `dbt docs serve` əmrlərindən istifadə edərək layihənin dokumentasiyasını yaratdım.
Lineage Graph vasitəsilə məlumat mənbələrinin, staging və marts modellərinin bir-birindən necə asılı olduğunu vizual formada göstərdim.
## 9. Source Freshness
`raw_orders` məlumat mənbəyi üçün freshness konfiqurasiyası əlavə etdim və `dbt source freshness` əmrini icra etdim.
Datasetdə məlumatın yüklənmə tarixini göstərən ayrıca sütun olmadığı üçün yoxlama məqsədilə `order_date` sütunundan istifadə etdim.
Son sifariş tarixi 09.04.2018 olduğu üçün nəticə `ERROR STALE` oldu.
Dataset statik olduğu üçün bu nəticə gözlənilən idi. Real layihədə freshness yoxlaması üçün məlumatın sistemə yüklənmə tarixindən istifadə etmək daha düzgün olardı.
## 10. Bonus tapşırıqları
### B1 — Incremental Model
`fct_orders` modelini table formasından incremental modelə çevirdim.
Bunun üçün `is_incremental()` funksiyasından istifadə etdim və `order_id` sütununu `unique_key` olaraq müəyyənləşdirdim.
Unique key mövcud sifarişlərin müəyyən edilməsi və uyğun strategiya ilə yenilənməsi üçün istifadə olunur. Unique key olmadıqda təkrar sətirlərin yaranması riski mövcuddur.
Modeli təkrar icra etdikdən sonra sifariş sayının və ümumi ödəniş məbləğinin dəyişmədiyini yoxladım.
Yeni sifarişlərin və gecikmiş ödənişlərin əlavə edilməsi kimi ssenariləri ayrıca test etmədim.
### B2 — dbt_utils
Layihəyə `dbt_utils` paketini əlavə etdim.
Ödəniş məlumatlarında minimum məbləğin sıfır olduğunu müəyyən etdikdən sonra `expression_is_true` testindən istifadə edərək mənfi ödəniş məbləğlərinin olub-olmadığını yoxladım.
Testi mövcud datasetə uyğun olaraq tətbiq etdim.
### B3 — Surrogate Key və Macro
`generate_customer_key` adlı macro yaratdım və `customer_id` əsasında yeni `customer_key` sütunu formalaşdırdım.
Yeni sütunu `dim_customers` modelinə əlavə etdim və unique, not_null testləri vasitəsilə yoxladım.
### B4 — Power BI Exposure
`export_customers` adlı macro vasitəsilə `dim_customers` modelini CSV formatına çıxardım və Power BI-a import etdim.
Müştəri məlumatları əsasında Customer Analytics Dashboard hazırladım.
Dashboard-da əldə etdiyim əsas nəticələr:

| Göstərici | Nəticə |
|---|---:|
| Total Customers | 100 |
| Total Orders | 99 |
| Total Customer Value | $1,672 |
| Average Customer Value | $16.72 |

Bundan əlavə, ən yüksək ödəniş məbləğinə malik müştəriləri və sifariş sayına görə müştəri paylanmasını vizuallaşdırdım.
`exposures.yml` faylında Power BI hesabatının `dim_customers` modelindən asılılığını müəyyən etdim və hesabatı Lineage Graph-a əlavə etdim.
Power BI bağlantısı CSV əsaslı olduğu üçün məlumatların yenilənməsi zamanı faylın yenidən export edilməsi tələb olunur.
### B5 — Payment Date Test
Ödəniş məlumatlarında tarix sütunu olmadığı üçün sifariş və ödəniş tarixlərini müqayisə edən əlavə testi tətbiq etmədim.
### B6 — dbt Cloud
dbt Cloud-da hesab yaratdım və layihənin qurulması mərhələsinə başladım. Lakin lokal DuckDB məlumat bazası mövcud bağlantı seçimləri arasında olmadığı üçün bu bonusu tamamlamadım.
Layihəni lokal dbt Core mühitində yekunlaşdırdım.
## 11. Yekun yoxlama
Bütün mərhələlərdən sonra `dbt build` əmrini icra etdim.

| Göstərici | Nəticə |
|---|---:|
| Models | 5 |
| Seeds | 3 |
| Sources | 3 |
| Data Tests | 16 |
| Exposures | 1 |
| PASS | 24 |
| WARN | 0 |
| ERROR | 0 |
| SKIP | 0 |
| NO-OP | 1 |
| TOTAL | 25 |

Bütün 16 data test uğurla tamamlandı.
NO-OP nəticəsi Exposure resursuna aiddir və xəta hesab edilmir. Source Freshness ayrıca icra edildiyi üçün onun nəticəsi bu build nəticəsinə daxil deyil.
## 12. Yekun
Layihə ərzində məlumatların yüklənilməsindən başlayaraq transformasiyası, modelləşdirilməsi, test edilməsi və vizuallaşdırılmasına qədər olan mərhələləri həyata keçirdim.
SQL kodlarını ayrı-ayrı sorğular formasında deyil, bir-birindən asılı modellər şəklində hazırladım.
Layihənin əsas tələblərini və 6 bonus tapşırığından 4-nü tamamladım. Nəticədə test edilmiş, dokumentasiyası hazırlanmış və Power BI hesabatında istifadə olunan Customer Orders Data Mart yaratdım.


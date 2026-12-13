# Ruby Gem Karar Laboratuvarı

**Vaka kartı — #5 Nisanur Akgül: Hazır gem ile kod tekrarını azaltmak**

| Başlık | Vaka |
|---|---|
| Problem | Tekrarlanan ANSI terminal durum biçimlendirmesini gem arkasında toplamak |
| İyileşen | Elle yazılan ANSI kaçış şablonu: karşılaştırma fixture'ında 3 → aktif `ColorAdapter` yolunda 0 |
| Bozulan | Dış bağımlılık/güvenlik yüzeyi: runtime gem sayısı 0 → 1 (`rainbow 3.1.1`) |
| TRIZ | **#24 Aracı:** Rainbow gem'ini `ColorAdapter` arkasında tut; çağıran CLI gem API'sine doğrudan bağlanmaz. |
| Jev karar noktası | Tekrarlanan biçimlendirme yaklaşımı: `stdlib` — Stdlib yeter; `wrapper_gem` — İnce sarmalayıcı + gem; `vendor` — Vendorla; `none` — Hiçbiri |

Uygulama Jev sonucunu ve terminal durum etiketlerini Rainbow üzerinden biçimlendirir. Gem `Gemfile`/`Gemfile.lock` içinde sabittir; Minitest yalnızca test grubu bağımlılığıdır. `AGENTS.md` önceki ödevden kalan stdlib-only sınırını bu devam ödevi için güncelledi. Ağ/JSON istemcisi standart kütüphaneleri kullanır. Seçenekler `data/case.json` içindedir.

### Önce/sonra: gerçek ölçüm

Beş eşleştirilmiş koşu; her koşuda **20.000 etiket × 3 renk biçimlendirme**. Önce el ile ANSI şablonları, sonra Rainbow + `ColorAdapter`. İki yol aynı girdileri ve renk kodlarını üretir; üç renk için çıktı parity testi geçti ve tüm iş yükünün toplam çıktı byte sayısı eşleşti. Her yol bir kez ısındırıldı; sıra koşular arasında dönüşümlü değiştirildi ve her ölçümden önce `GC.start` çağrıldı. `CLOCK_MONOTONIC` kullanıldı. Ruby 3.4.13 / Windows:

| Koşu | Önce: manuel ANSI (ms) | Sonra: Rainbow (ms) |
|---:|---:|---:|
| 1 | 10.357 | 134.618 |
| 2 | 9.684 | 134.870 |
| 3 | 9.650 | 138.651 |
| 4 | 9.946 | 136.749 |
| 5 | 9.474 | 139.133 |
| **Ortalama** | **9.822** | **136.804** |
| **Minimum** | **9.474** | **134.618** |
| **Maksimum** | **10.357** | **139.133** |
| Örnek std sapma | 0.343 | 2.083 |
| Değişim katsayısı | 3.5% | 1.5% |

Süre değişimi `(önce − sonra) / önce × 100` = **−1292.8%**; Rainbow yolu bu iş yükünde yaklaşık **13.93× daha yavaş**. Bu gerçek yerel süre ölçümüdür; yalnızca bu sentetik terminal biçimlendirme yükünü temsil eder. Düşük CV değerleri ölçüm saçılımının görece küçük olduğunu gösterir.

**Kod tekrarı göstergesi:** karşılaştırma fixture'ı üç elle ANSI escape şablonu kullanır. Aktif adapter yolundaki kaçış şablonları kaynak taramasında **0**; renk/reset kodlamasını gem üstleniyor. Bu statik kaynak ölçümüdür, satır sayısı veya tüm projedeki kod miktarı değildir. Manuel baseline kıyas için benchmark içinde tutulur.

**Bağımlılık/güvenlik göstergesi:** runtime gem sayısı **0 → 1**; lockfile ayrıca Minitest test bağımlılığını içerir. Bu kaba bağımlılık sayımıdır, zafiyet olasılığı veya CVE taraması değildir.

### Gem yavaşlığının nedeni

Rainbow'ın soğuk `require` süresi bu çalıştırmada **5.578 ms** ölçüldü ve beş koşunun sürelerine dahil edilmedi. Bu bir defalık yükleme, her batch'teki yaklaşık 127 ms farkı açıklamıyor. Rainbow kaynak kodu her renk uygulamasında wrapper/presenter nesneleri ve yeni stringler oluşturuyor; SGR kodu `StringUtils` ile ekleniyor. Manuel karşılaştırma doğrudan interpolasyonla ANSI dizisi kuruyor. Süre saçılımı düşük olduğundan gözlenen fark ölçüm gürültüsüyle açıklanmıyor. Bu, kaynak incelemesi ve mikrobenchmark ile sınırlı bir açıklamadır; profiler allocation sayımı yapılmadı.

### Canlı Jev doğrulaması

Son canlı istek `wrapper_gem` seçti: **66.3%**, uçtan uca **549 ms**. Bu değer yalnızca o isteğe aittir; olasılıklar API yanıtından geldi.

**Kurulum:** Ruby 3.4, Bundler, `bundle install`
**Canlı sunum:** `$env:GEMINI_API_KEY = "..."` ardından `bundle exec ruby yenilik.rb`
**Test:** `bundle exec ruby -Itest -e "Dir['test/test_*.rb'].each { |f| require_relative f }"`

## Yapamadıklarım

- Rainbow bu ölçüm işinde biçimlendirme tekrarını azaltırken belirgin çalışma zamanı maliyeti ekliyor; başka bir renk gem'i veya gerçek üretim terminali yükü kıyaslanmadı.
- CVE/zafiyet taraması ve profiler ile allocation sayımı yapılmadı.

GitHub repo public ve son commit ile push edilmiştir. Jev `Hiçbiri` seçerse çözüm uydurulmaz; API hatası da model seçimi gibi gösterilmez.

# Ruby Gem Karar Laboratuvarı

**Vaka kartı — #5 Nisanur Akgül: Hazır gem ile kod tekrarını azaltmak**

| Başlık | Vaka |
|---|---|
| Problem | Tekrarlanan ANSI terminal durum biçimlendirmesini gem arkasında toplamak |
| İyileşen | Elle ANSI kaçış şablonu: baseline fixture'ında 3 → Rainbow adapter yolunda 0 |
| Bozulan | Dış bağımlılık/güvenlik yüzeyi: runtime gem sayısı 0 → 1 (`rainbow 3.1.1`) |
| TRIZ | **#24 Aracı:** `ColorAdapter` gem API'sini uygulamadan saklar; sağlayıcı değişikliği tek noktada kalır. |
| Jev karar noktası | `stdlib` — Stdlib yeter; `wrapper_gem` — İnce sarmalayıcı + gem; `vendor` — Vendorla; `none` — Hiçbiri |

**Çalıştır:** `bundle exec ruby yenilik.rb`
**Kurulum:** Ruby 3.4, Bundler ve `bundle install`. Canlı Jev için PowerShell'de `$env:GEMINI_API_KEY = "..."` ayarla. **Test:** `bundle exec ruby -Itest -e "Dir['test/test_*.rb'].each { |f| require_relative f }"`

**Yapamadıklarım:** CVE/zafiyet taraması ve profiler ile allocation sayımı yapılmadı. Rainbow bu benchmark işinde kodlama tekrarını azaltırken belirgin süre maliyeti ekliyor; sonuçlar aşağıda olduğu gibi raporlandı.

### Beş koşu — gerçek yerel ölçüm

Ruby 3.4.13 / Windows. Her koşu aynı 20.000 etiket üzerinde üç rengi biçimlendirir:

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

Süre değişimi `(önce − sonra) / önce × 100` = **−1292.8%**; gem yolu yaklaşık **13.93× daha yavaş**. Değişim katsayısı (CV): manuel **3.5%**, gem **1.5%**.

### Ölçümün adilliği ve kod tekrarı

İki yol aynı girdileri ve ANSI renk/reset çıktısını üretir. Her renk için parity kontrolü geçer. Ölçümden önce her yol 1.000 etiketlik birer ısınma koşusu çalıştırır; toplam çıktı byte sayıları eşleşir. Beş ölçümde sıra dönüşümlü değiştirilir, her örnek öncesi `GC.start` çalıştırılır ve süre `CLOCK_MONOTONIC` ile alınır. CLI her ham koşuyu, ortalama/min/maks, örnek standart sapmayı ve CV değerini gösterir.

**Kod tekrarı göstergesi:** baseline formatter üç elle yazılmış ANSI escape şablonu kullanır. Kaynak taraması aktif `ColorAdapter` yolunda **0** escape şablonu bulur; renk/reset dizilerini Rainbow üretir. Bu statik kaynak sayımıdır; satır sayısı veya tüm proje karmaşıklığı değildir. Baseline yalnızca adil kıyas için benchmark fixture'ında durur.

**Bağımlılık göstergesi:** runtime gem **0 → 1**; lockfile Minitest test bağımlılığını da içerir. Bu bağımlılık yüzeyi için kaba sayımdır, CVE taraması değildir.

### Gem süre farkının nedeni

Soğuk `require "rainbow"` bu çalıştırmada **5.578 ms** sürdü; bu tek seferlik yükleme beş koşunun sürelerine dahil değil. Dolayısıyla yaklaşık 127 ms/batch farkı gem yüklemesinden kaynaklanmıyor. Rainbow kaynak kodunda her renk çağrısı wrapper/presenter nesneleri ve yeni stringler oluşturuyor, SGR kodunu `StringUtils` ile ekliyor. Manuel formatter ANSI dizisini doğrudan interpolasyonla kuruyor. CV değerleri düşük olduğundan bu örnekte fark ölçüm gürültüsüyle açıklanmıyor. Bu açıklama kaynak incelemesi ve mikrobenchmark ile sınırlı; allocation profiler çalıştırılmadı.

### Canlı Jev doğrulaması

Son canlı çağrı `wrapper_gem` seçti: API olasılığı **66.3%**, uçtan uca yanıt **549 ms**. Bu tek çağrının ölçümüdür. Olasılıklar modelin API yanıtından ayrıştırılır. Jev `Hiçbiri` derse çözüm üretilmez; API hatası seçim/başarı gibi gösterilmez.

### Durum

GitHub deposu public; `master` son commit ile eşleşecek şekilde push edildi. `AGENTS.md` eski stdlib-only kısıtını bu devam ödevinin gem şartıyla uyumlu hâle getirir. HTTP/JSON istemcisi ve testler standart kütüphanelerde/Minitest'te kalır; Rainbow 3.1.1 `Gemfile` ve `Gemfile.lock` içinde sabitlenmiştir. Seçenekler `data/case.json` içindedir.

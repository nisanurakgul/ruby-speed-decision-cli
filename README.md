# Ruby Gem Karar Laboratuvarı

**Vaka kartı — #5 Nisanur Akgül: Hazır gem ile kod tekrarını azaltmak**

| Başlık | Vaka |
|---|---|
| Problem | Tekrarlanan terminal durum biçimlendirmesini hazır gem ile azaltma |
| İyileşen | Tekrarsız, kısa kod: elle ANSI biçimlendirme yapıları 3 → 1 adapter |
| Bozulan | Dışa bağımlılık/güvenlik yüzeyi: runtime lockfile girdisi 0 → 1 gem |
| TRIZ | **#24 Aracı:** Rainbow gem'i tek `ColorAdapter` arkasında tutarak sağlayıcı API'sini izole et. |
| Jev kararı | `stdlib` — Stdlib yeter; `wrapper_gem` — İnce sarmalayıcı + gem; `vendor` — Vendorla; `none` — Hiçbiri |

Uygulama CLI çıktılarının renkli durum etiketlerinde Rainbow gem'ini gerçekten `ColorAdapter` üzerinden çağırır. Sürüm `3.1.1` `Gemfile` ve `Gemfile.lock` içinde sabitlenmiştir. Minitest yalnızca test grubu bağımlılığıdır. `AGENTS.md`, önceki ödevden kalan stdlib-only sınırını bu vaka için güncelledi; HTTP/JSON API istemcisi Ruby standart kütüphanelerinde kalır. Seçenekler `data/case.json` dosyasındadır.

### Önce/sonra ölçüm — gerçek yerel benchmark

Aynı 20.000 etiket, her etikete 3 renk uygulaması, 5 koşu. Ruby 3.4.13 / Windows, `bundle exec ruby yenilik.rb` çalıştırması:

| Koşu | Önce: elle ANSI (ms) | Sonra: Rainbow gem (ms) |
|---:|---:|---:|
| 1 | 13.968 | 182.441 |
| 2 | 4.696 | 158.113 |
| 3 | 4.719 | 143.731 |
| 4 | 5.213 | 149.506 |
| 5 | 4.868 | 134.812 |
| **Ortalama** | **6.693** | **153.721** |
| **Minimum** | **4.696** | **134.812** |
| **Maksimum** | **13.968** | **182.441** |

Ortalama süre değişimi `(önce − sonra) / önce × 100` = **−2196.7%**; Rainbow bu mikrobenchmark'ta yaklaşık **22.15× daha yavaş**. Kısalık ölçütü elle ANSI biçimlendirme noktalarını 3'ten 1 adapter'a indiriyor (**−66.7%**, statik tasarım sayımı). Bağımlılık ölçütü runtime lockfile girdisini 0'dan 1'e çıkarıyor (**+1**). Lockfile ayrıca Minitest test bağımlılığını içerir. Benchmark sentetik biçimlendirme işidir ama aynı Rainbow adapter'ı gerçek CLI çıktısında da kullanılır. Süre yerel gerçek yürütme ölçümüdür; güvenlik açığı ölçümü değildir.

**Çalıştır:** `bundle exec ruby yenilik.rb`
**Test:** `bundle exec ruby -Itest -e "Dir['test/test_*.rb'].each { |f| require_relative f }"`
**Kurulum:** Ruby 3.4, Bundler, `bundle install`. Canlı Jev için `GEMINI_API_KEY` ortam değişkeni gerekir. Başarılı kararın uçtan uca süresi ms olarak gösterilir; API hatası başarı ya da modelin “Hiçbiri” seçimi gibi raporlanmaz.

## Yapamadıklarım

- Canlı Jev isteği `generativelanguage.googleapis.com` DNS çözümlemesi hatasıyla başarısız oldu; olasılık veya model seçimi alınmadı. Sahte modelle ayrıştırma, ms gösterimi ve “Hiçbiri” güvenli davranış testleri ağa çıkmadan geçti.
- `github.com` DNS tekrar erişilemedi. Yerel commitler korunuyor; uzak depoya push yapılamadı ve public erişim doğrulanamadı.

CLI'da Jev `Hiçbiri` seçerse `DependencyCase#report` çözüm üretmeden durur. Renk gem'inin güvenliği değerlendirilmiş sayılmaz; lockfile girdisi bağımlılık yüzeyinin kaba ölçüsüdür.


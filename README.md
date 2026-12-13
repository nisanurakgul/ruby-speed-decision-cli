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
| 1 | 16.814 | 165.122 |
| 2 | 5.717 | 156.930 |
| 3 | 8.450 | 155.474 |
| 4 | 7.736 | 157.573 |
| 5 | 7.502 | 228.365 |
| **Ortalama** | **9.244** | **172.693** |
| **Minimum** | **5.717** | **155.474** |
| **Maksimum** | **16.814** | **228.365** |

Ortalama süre değişimi `(önce − sonra) / önce × 100` = **−1768.2%**; Rainbow bu mikrobenchmark'ta yaklaşık **18.68× daha yavaş**. Kısalık ölçütü elle ANSI biçimlendirme noktalarını 3'ten 1 adapter'a indiriyor (**−66.7%**, statik tasarım sayımı). Bağımlılık ölçütü runtime lockfile girdisini 0'dan 1'e çıkarıyor (**+1**). Lockfile ayrıca Minitest test bağımlılığını içerir. Benchmark sentetik biçimlendirme işidir ama aynı Rainbow adapter'ı gerçek CLI çıktısında da kullanılır. Süre yerel gerçek yürütme ölçümüdür; güvenlik açığı ölçümü değildir.

Canlı Jev doğrulaması: `wrapper_gem` seçildi, API olasılığı **56.6%**, uçtan uca yanıt **396 ms**. Bu değer sadece o canlı çağrı için geçerlidir.

**Çalıştır:** `bundle exec ruby yenilik.rb`
**Test:** `bundle exec ruby -Itest -e "Dir['test/test_*.rb'].each { |f| require_relative f }"`
**Kurulum:** Ruby 3.4, Bundler, `bundle install`. Canlı Jev için `GEMINI_API_KEY` ortam değişkeni gerekir. Başarılı kararın uçtan uca süresi ms olarak gösterilir; API hatası başarı ya da modelin “Hiçbiri” seçimi gibi raporlanmaz.

## Yapamadıklarım

- Rainbow benchmark'ı bu yükte helper gem yolunun daha yavaş olduğunu gösterdi; kod tekrarını azaltmak için geldiği halde uygulama katmanı başına performans bedeli var. Bu trade-off sonuç olarak raporlandı.
- Lockfile girdisi güvenlik yüzeyinin kaba sayımıdır; ayrıca bir CVE/security audit çalıştırılmadı.

GitHub repo public ve güncel commitler push edildi. CLI'da Jev `Hiçbiri` seçerse `DependencyCase#report` çözüm üretmeden durur. API hatası olursa seçim/olasılık uydurulmaz.

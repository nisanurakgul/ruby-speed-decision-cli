# Ruby Gem Karar Laboratuvarı

**Vaka kartı — #5 Nisanur Akgül: Hazır gem ile kod tekrarını azaltmak**

| Başlık | Vaka |
|---|---|
| Problem | Tekrarlanan ortak işlemleri gem ile azaltma kararı |
| İyileşen | Tekrarsız, kısa kod (aynı normalizasyon işleminin kopya sayısı: 3 → 1) |
| Bozulan | Dışa bağımlılık ve güvenlik yüzeyi (Gemfile.lock girdileri) |
| TRIZ | **#24 Aracı:** Gem'i ince bir sarmalayıcı arkasında tut; uygulama gem API'sine doğrudan bağlanmasın. |
| Jev kararı | `stdlib` — Stdlib yeter; `wrapper_gem` — İnce sarmalayıcı + gem; `vendor` — Vendorla; `none` — Hiçbiri |

**Karar mekanizması:** seçenekler `data/case.json` dosyasından gelir; Jev olasılıkları API cevabından ayrıştırılır. `none` seçilince öneri uydurulmaz. API erişilemezse de Jev seçimi diye `none` gösterilmez; karar yok ve çözüm uygulanmadı diye raporlanır.

| Koşu | Önce: 3 kopya (ms) | Sonra: tek helper (ms) |
|---:|---:|---:|
| 1 | 72.791 | 84.266 |
| 2 | 48.528 | 100.094 |
| 3 | 99.426 | 83.978 |
| 4 | 67.503 | 94.104 |
| 5 | 65.688 | 97.720 |
| **Ortalama** | **70.787** | **92.033** |
| **Minimum** | **48.528** | **83.978** |
| **Maksimum** | **99.426** | **100.094** |

Beş koşu, aynı 20.000 öğe × 3 normalizasyon işlemi; Ruby 3.4.13, bu geliştirme makinesinde. Süre farkı `(önce − sonra) / önce × 100` = **−30.0%** (helper benchmark'ta yavaşladı). Kopya işlem tanımı 3 → 1 (−66.7%). Lockfile gem girdisi 0 → 0; gem eklenmediği için güvenlik/dependency trade-off'u **ölçülmedi**. Bu benchmark gem adoption benefit'i kanıtlamıyor.

**Çalıştır:** `ruby yenilik.rb`
**Test:** `ruby -Itest -e "Dir['test/test_*.rb'].each { |f| require_relative f }"`
**Gereksinim:** Ruby 3.4, mevcut proje talimatına uygun olarak yalnızca standart kütüphaneler. Canlı Jev için `GEMINI_API_KEY` ortam değişkeni gerekir; anahtar kaynak koda veya loglara yazılmaz. Karar ms süresi ekranda gösterilir.

## Yapamadıklarım

- Proje `AGENTS.md` yönergesi yalnızca standart kütüphanelere izin verdiğinden gerçek hazır gem ekleyip kullanmadım. Bu nedenle vaka isteğinin gem ile kod tekrarını azaltan tam çözümüne ulaşılmadı; Jev'in `wrapper_gem` seçeneği şu an yalnızca plan/prototip raporlar.
- Mikrobenchmark yalnızca aynı normalizasyon işinin kopyalı ve helper uygulamalarını karşılaştırır; kod güvenliğini veya gerçek gem etkisini ölçmez.
- Bu ortamda GitHub DNS erişimi başarısız olduğu için public repo doğrulaması ve push yapılamadı. Canlı Jev yanıtı da ağ/DNS erişimi olmadığından doğrulanamadı.

"Hiçbiri" ve API hatası yolları otomatik çözüm üretmez. Gemfile.lock sayımı paket adlarını listeler; güvenlik açığı taraması değildir.

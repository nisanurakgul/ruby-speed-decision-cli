# frozen_string_literal: true

require_relative "dependency_case"
require_relative "decision_client"
require_relative "color_adapter"

class InnovationCLI
  def initialize(input: $stdin, output: $stdout, client: nil, case_tool: DependencyCase.new)
    @input = input
    @output = output
    @client = client
    @case_tool = case_tool
    @style = ColorAdapter.new(enabled: @output.tty?)
  end

  def run
    @output.puts "Ruby Gem Karar Laboratuvarı — Nisanur Akgül"
    @output.puts "Çelişki: tekrarsız/kısa kod ↔ dışa bağımlılık ve güvenlik riski"
    @output.puts "TRIZ #24 Aracı: bağımlılığı tek ince sarmalayıcı arkasında tut."
    @output.puts "Gemfile.lock paketleri: #{@case_tool.lockfile_gems.join(', ')}"
    @output.puts "Jev seçenekleri: #{@case_tool.options.map { |key, label| "#{key}=#{label}" }.join(' | ')}"
    @output.puts ""
    @output.print "Tekrarlanan bağımlılık işi / örneği (boş bırakınca çıkış): "
    context = @input.gets&.strip
    return if context.nil? || context.empty?

    choice, probabilities, latency = decide(context)
    @output.puts @style.success("Jev: #{@case_tool.options.fetch(choice)} | ms: #{latency}") if choice
    @output.puts @style.failure("Jev: yanıt yok | ms: ölçülemedi") unless choice
    @output.puts "Olasılıklar: #{probabilities.map { |key, value| "#{@case_tool.options.fetch(key)}=#{format('%.1f%%', value * 100)}" }.join(' | ')}" if probabilities
    if choice
      outcome = @case_tool.report(choice)
      @output.puts(choice == "none" ? @style.caution(outcome.fetch(:message)) : @style.success(outcome.fetch(:message)))
    else
      @output.puts "Jev kararı yok; çözüm uygulanmadı."
    end
    show_measurements(@case_tool.benchmark)
    @output.puts "Gemfile.lock: #{@case_tool.lockfile_gems.length} doğrudan/bağımlı gem girdisi (kilit dosyasından sayım)."
  end

  private

  def decide(context)
    raise "GEMINI_API_KEY is not set" unless @client || ENV.key?("GEMINI_API_KEY")

    @client ||= DecisionClient.new(api_key: ENV.fetch("GEMINI_API_KEY"))
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    result = @client.choose(context: context, question: @case_tool.question, options: @case_tool.options)
    ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round
    [result.fetch(:choice), result.fetch(:probabilities), ms]
  rescue StandardError => error
    @output.puts "Canlı Jev kararı alınamadı: #{error.message}"
    @output.puts "API olmadan seçenek seçilmiyor; ölçüm raporu yine gösteriliyor."
    [nil, nil, nil]
  end

  def show_measurements(result)
    @output.puts "\nRenk formatlama benchmark'ı — gerçek ölçüm (#{result.fetch(:runs)} koşu × #{result.fetch(:items)} öğe):"
    @output.puts "Ölçüt          | Önce (elle ANSI) | Sonra (Rainbow gem)"
    %i[average minimum maximum].zip(%w[Ortalama Min Maks]).each do |key, label|
      before = result.fetch(:before).fetch(key)
      after = result.fetch(:after).fetch(key)
      @output.puts "#{label.ljust(14)} | #{format('%9.3f ms', before)}      | #{format('%9.3f ms', after)}"
    end
    before_avg = result.fetch(:before).fetch(:average)
    after_avg = result.fetch(:after).fetch(:average)
    improvement = ((before_avg - after_avg) / before_avg) * 100
    @output.puts "Her koşu ms — önce: #{result.fetch(:before).fetch(:samples).join(', ')}"
    @output.puts "Her koşu ms — sonra: #{result.fetch(:after).fetch(:samples).join(', ')}"
    @output.puts "Ortalama süre değişimi: #{format('%+.1f%%', improvement)} (negatif değer gem yolunun daha yavaş olduğunu gösterir)."
    @output.puts "Ham süre saçılımı (std sapma): önce #{result.fetch(:before).fetch(:standard_deviation)} ms (CV #{result.fetch(:before).fetch(:coefficient_of_variation)}%); gem #{result.fetch(:after).fetch(:standard_deviation)} ms (CV #{result.fetch(:after).fetch(:coefficient_of_variation)}%)."
    @output.puts "Kod tekrarı göstergesi: elle ANSI şablonu #{result.fetch(:ansi_templates_before)} → #{result.fetch(:ansi_templates_after)}; runtime gem: #{result.fetch(:gems_before)} → #{result.fetch(:gems_after)}."
    @output.puts "Rainbow require yüklemesi: #{result.fetch(:rainbow_load_ms)} ms (benchmark sürelerine dahil değil, tek seferlik)."
    @output.puts "Aynı ANSI çıktısı parity kontrolünden geçti. Sentetik iş yükü; güvenlik açığı denetimi değildir."
  end
end

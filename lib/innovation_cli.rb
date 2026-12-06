# frozen_string_literal: true

require_relative "catalog"
require_relative "scorecard"
require_relative "decision_client"

class InnovationCLI
  STEPS = [
    ["Problem", Catalog::PROBLEMS, "Which software engineering problem best matches the user's situation?"],
    ["Trade-off", Catalog::IMPACTS, "Which negative effect is most likely when addressing the selected problem?"]
  ].freeze

  def initialize(input: $stdin, output: $stdout, client: nil)
    @input = input
    @output = output
    @client = client
  end

  def run
    @output.puts "Yazılım Mühendisliği için Yenilik Algoritması"
    loop do
      @output.print "\n1) Niyetini / problemini kısaca yaz (boş bırakınca çıkış): "
      intention = @input.gets&.strip
      break if intention.nil? || intention.empty?

      @client ||= DecisionClient.new if ENV.key?("GEMINI_API_KEY")
      results = []
      STEPS.each do |title, options, question|
        user_choice = ask_choice(title, options)
        begin
          raise "GEMINI_API_KEY is not set" unless @client

          prior_answers = results.map do |prior|
            "#{prior.fetch(:title)}=#{prior.fetch(:options).fetch(prior.fetch(:user))}"
          end
          context = ([intention] + prior_answers).join("; ")
          start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
          model = @client.choose(context: context, question: question, options: options)
          elapsed_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round
          results << { title: title, options: options, user: user_choice, model: model, ms: elapsed_ms }
        rescue StandardError => e
          @output.puts "Model yanıtı kullanılamadı (#{e.message}); bu adım puanlanmadı."
          results << { title: title, options: options, user: user_choice, model: nil, ms: nil }
        end
      end
      chosen_impact = results.fetch(1).fetch(:user)
      options = Catalog.solutions_for(chosen_impact)
      title = "TRIZ solution"
      question = "Which software engineering principle best resolves #{Catalog::IMPACTS.fetch(chosen_impact)}?"
      user_choice = ask_choice(title, options)
      begin
        raise "GEMINI_API_KEY is not set" unless @client

        start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
        model = @client.choose(context: "#{intention}; selected problem: #{Catalog::PROBLEMS.fetch(results.fetch(0).fetch(:user))}; contradiction: #{Catalog::IMPACTS.fetch(chosen_impact)}",
                               question: question, options: options)
        elapsed_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round
        results << { title: title, options: options, user: user_choice, model: model, ms: elapsed_ms }
      rescue StandardError => e
        @output.puts "Model yanıtı kullanılamadı (#{e.message}); bu adım puanlanmadı."
        results << { title: title, options: options, user: user_choice, model: nil, ms: nil }
      end
      print_card(intention, results)
    end
  rescue KeyError => e
    @output.puts "Karar modeli yanıtı eksik: #{e.message}"
  end

  private

  def ask_choice(title, options)
    @output.puts "\n#{title}:"
    options.each_with_index { |(key, label), i| @output.puts "  #{i + 1}. #{label}" }
    loop do
      @output.print "Seçimin (1-#{options.length}): "
      value = @input.gets
      return options.keys.last unless value
      index = Integer(value, exception: false)
      return options.keys.fetch(index - 1) if index && index.between?(1, options.length)

      @output.puts "Geçerli bir numara gir."
    end
  end

  def print_card(intention, results)
    @output.puts "\n=== KARNE ==="
    @output.puts "Niyet: #{intention}"
    total = 0
    scored_count = 0
    results.each do |result|
      model = result.fetch(:model)
      unless model
        @output.puts "#{result.fetch(:title)}: model sonucu yok; puanlanmadı."
        next
      end
      score = Scorecard.penalty(model.fetch(:probabilities), result.fetch(:user))
      total += score.fetch(:penalty)
      scored_count += 1
      chosen_label = result.fetch(:options).fetch(score.fetch(:top))
      @output.puts format("%s: model %s (%0.1f%%), sen %s → %d ceza | %d ms",
                          result.fetch(:title), chosen_label, score.fetch(:probability) * 100,
                          result.fetch(:options).fetch(result.fetch(:user)), score.fetch(:penalty), result.fetch(:ms))
      if score.fetch(:second)
        key, probability = score.fetch(:second)
        @output.puts format("  İkinci aday: %s (%0.1f%%)", result.fetch(:options).fetch(key), probability.to_f * 100)
      end
    end
    if scored_count.positive?
      @output.puts "Toplam ceza: #{total} | Seviye: #{Scorecard.level(total)}"
    else
      @output.puts "Model puanı hesaplanamadı (puanlanmış adım yok)."
    end
    solution = results.fetch(2).fetch(:user)
    @output.puts "TRIZ notu: #{Catalog::DESCRIPTIONS.fetch(solution)}"
    @output.puts "Süre notu: Gösterilen süre bu API çağrısının uçtan uca ölçümüdür. Ödev metni generative LLM için 5–11 sn örnek aralığı verir; Google Gemini Decision için 50–100 ms model ve 150–250 ms uçtan uca bildiriyor."
  end
end

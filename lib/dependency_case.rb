# frozen_string_literal: true

require "json"
require "benchmark"

class DependencyCase
  RUNS = 5
  ITEMS = 20_000

  def initialize(path: File.expand_path("../data/case.json", __dir__), lock_path: File.expand_path("../Gemfile.lock", __dir__))
    @case = JSON.parse(File.read(path))
    @lock_path = lock_path
  end

  def options
    @case.fetch("options")
  end

  def question
    @case.fetch("decision_question")
  end

  def lockfile_gems
    return [] unless File.file?(@lock_path)

    File.readlines(@lock_path).filter_map do |line|
      match = line.match(/^    ([A-Za-z0-9_-]+) \(/)
      match && match[1]
    end.uniq
  end

  def benchmark
    before = Array.new(RUNS) { measure { duplicated_format(ITEMS) } }
    after = Array.new(RUNS) { measure { shared_format(ITEMS) } }
    { before: summarize(before), after: summarize(after), runs: RUNS, items: ITEMS }
  end

  def report(choice)
    return { applied: false, message: "Hiçbiri seçildi; çözüm önerilmedi." } if choice == "none"
    return { applied: false, message: "Seçilen yaklaşım bu stdlib prototipinde uygulanmadı; inceleme gerekir." } unless %w[stdlib wrapper_gem vendor].include?(choice)

    { applied: true, message: "#24 Aracı prototipi: aynı normalizasyon üç kopya yerine tek helper'da tanımlandı. Bu seçim bir gem kurmaz veya çalıştırmaz.", approach: choice }
  end

  private

  def duplicated_format(count)
    count.times do |index|
      value = "  gem-#{index}  "
      value.strip.downcase.gsub("-", "_")
      value.strip.downcase.gsub("-", "_")
      value.strip.downcase.gsub("-", "_")
    end
  end

  def shared_format(count)
    count.times do |index|
      value = "  gem-#{index}  "
      normalize_name(value)
      normalize_name(value)
      normalize_name(value)
    end
  end

  def normalize_name(value)
    value.strip.downcase.gsub("-", "_")
  end

  def measure
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    yield
    (Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000.0
  end

  def summarize(values)
    { samples: values.map { |value| value.round(3) }, average: (values.sum / values.length).round(3),
      minimum: values.min.round(3), maximum: values.max.round(3) }
  end
end

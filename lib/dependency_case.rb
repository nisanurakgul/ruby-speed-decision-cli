# frozen_string_literal: true

require "json"
require_relative "color_adapter"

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

  def runtime_gems
    gemfile = File.expand_path("../Gemfile", __dir__)
    return [] unless File.file?(gemfile)

    File.readlines(gemfile).filter_map do |line|
      next if line.include?("group: :test")

      match = line.match(/^gem\s+["']([^"']+)["']/)
      match && match[1]
    end.uniq
  end

  def benchmark
    before = Array.new(RUNS) { measure { manual_color_batch(ITEMS) } }
    after = Array.new(RUNS) { measure { gem_color_batch(ITEMS) } }
    { before: summarize(before), after: summarize(after), runs: RUNS, items: ITEMS,
      copies_before: 3, adapters_after: 1, gems_before: 0, gems_after: runtime_gems.length }
  end

  def report(choice)
    return { applied: false, message: "Hiçbiri seçildi; çözüm önerilmedi." } if choice == "none"
    return { applied: false, message: "Seçilen yaklaşım bu prototipte uygulanmadı; inceleme gerekir." } unless %w[stdlib wrapper_gem vendor].include?(choice)

    return { applied: false, message: "Stdlib yeter seçildi; gem'i alternatif olarak kullanmaya devam et." , approach: choice } if choice == "stdlib"
    return { applied: false, message: "Vendor seçildi; vendorlama otomatik yapılmadı.", approach: choice } if choice == "vendor"

    { applied: true, message: "#24 Aracı etkin: Rainbow gem'i tek ColorAdapter arkasından kullanılıyor.", approach: choice }
  end

  private

  def manual_color_batch(count)
    Rainbow.enabled = true
    count.times do |index|
      text = "status-#{index}"
      "\e[32m#{text}\e[0m"
      "\e[33m#{text}\e[0m"
      "\e[31m#{text}\e[0m"
    end
  end

  def gem_color_batch(count)
    Rainbow.enabled = true
    adapter = ColorAdapter.new
    count.times do |index|
      text = "status-#{index}"
      adapter.success(text)
      adapter.caution(text)
      adapter.failure(text)
    end
  ensure
    Rainbow.enabled = false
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

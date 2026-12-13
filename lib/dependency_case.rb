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
    verify_output_equivalence
    manual_byte_total = manual_color_batch(1_000)
    gem_byte_total = gem_color_batch(1_000)
    raise "Manual and Rainbow workload output sizes differ" unless manual_byte_total == gem_byte_total
    before = []
    after = []
    RUNS.times do |index|
      if index.even?
        before << measure { manual_color_batch(ITEMS) }
        after << measure { gem_color_batch(ITEMS) }
      else
        after << measure { gem_color_batch(ITEMS) }
        before << measure { manual_color_batch(ITEMS) }
      end
    end
    { before: summarize(before), after: summarize(after), runs: RUNS, items: ITEMS,
      ansi_templates_before: ansi_template_count(manual_method_source(File.read(__FILE__))),
      ansi_templates_after: ansi_template_count(File.read(File.expand_path("color_adapter.rb", __dir__))),
      gems_before: 0, gems_after: runtime_gems.length, rainbow_load_ms: ColorAdapter::LOAD_TIME_MS.round(3) }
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
    bytes = 0
    count.times do |index|
      text = "status-#{index}"
      bytes += "\e[32m#{text}\e[0m".bytesize
      bytes += "\e[33m#{text}\e[0m".bytesize
      bytes += "\e[31m#{text}\e[0m".bytesize
    end
    bytes
  end

  def gem_color_batch(count)
    Rainbow.enabled = true
    adapter = ColorAdapter.new
    bytes = 0
    count.times do |index|
      text = "status-#{index}"
      bytes += adapter.success(text).bytesize
      bytes += adapter.caution(text).bytesize
      bytes += adapter.failure(text).bytesize
    end
    bytes
  ensure
    Rainbow.enabled = false
  end

  def verify_output_equivalence
    Rainbow.enabled = true
    adapter = ColorAdapter.new
    expected = ["\e[32mparity\e[0m", "\e[33mparity\e[0m", "\e[31mparity\e[0m"]
    actual = [adapter.success("parity"), adapter.caution("parity"), adapter.failure("parity")]
    raise "Manual and Rainbow formatting output differs" unless actual == expected
  ensure
    Rainbow.enabled = false
  end

  def ansi_template_count(source)
    source.scan(/\\e\[\d{2}m/).length
  end

  def manual_method_source(source)
    match = source.match(/^  def manual_color_batch\b.*?^  end$/m)
    raise "Manual benchmark implementation was not found" unless match

    match[0]
  end

  def measure
    GC.start
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    checksum = yield
    elapsed_ms = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000.0
    raise "Formatting workload returned no output" unless checksum.positive?

    elapsed_ms
  end

  def summarize(values)
    mean = values.sum / values.length
    variance = values.sum { |value| (value - mean)**2 } / (values.length - 1)
    { samples: values.map { |value| value.round(3) }, average: mean.round(3),
      minimum: values.min.round(3), maximum: values.max.round(3),
      standard_deviation: Math.sqrt(variance).round(3), coefficient_of_variation: (Math.sqrt(variance) / mean * 100).round(1) }
  end
end

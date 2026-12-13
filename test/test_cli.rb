# frozen_string_literal: true

require "minitest/autorun"
require "stringio"
require_relative "../lib/innovation_cli"

class InnovationCLITest < Minitest::Test
  class StubDecisionClient
    attr_reader :calls

    def initialize(choice: "wrapper_gem")
      @choice = choice
      @calls = []
    end

    def choose(context:, question:, options:)
      @calls << [context, question, options]
      { choice: @choice, probabilities: options.keys.to_h { |key| [key, key == @choice ? 0.7 : 0.1] } }
    end
  end

  class StubCase
    def options
      { "stdlib" => "Stdlib yeter", "wrapper_gem" => "İnce sarmalayıcı + gem", "none" => "Hiçbiri" }
    end

    def question = "choose"
    def lockfile_gems = ["bundler"]
    def report(choice) = choice == "none" ? { applied: false, message: "Hiçbiri seçildi; çözüm önerilmedi." } : { applied: true, message: "adapter applied" }
    def benchmark
      summary = { samples: [1, 2, 3, 4, 5], average: 3, minimum: 1, maximum: 5,
                  standard_deviation: 1, coefficient_of_variation: 33.3 }
      { before: summary, after: summary, runs: 5, items: 10,
        ansi_templates_before: 3, ansi_templates_after: 0, gems_before: 0, gems_after: 1,
        rainbow_load_ms: 2.0 }
    end
  end

  def test_live_decision_and_measurement_table
    input = StringIO.new("repeat work\n")
    output = StringIO.new
    client = StubDecisionClient.new
    InnovationCLI.new(input: input, output: output, client: client, case_tool: StubCase.new).run
    assert_equal 1, client.calls.length
    assert_includes output.string, "ms:"
    assert_includes output.string, "Ortalama"
    assert_includes output.string, "ANSI şablonu"
    assert_includes output.string, "Rainbow require yüklemesi"
    assert_includes output.string, "saçılım"
    assert_includes output.string, "adapter applied"
  end

  def test_none_is_not_replaced_with_a_solution
    output = StringIO.new
    InnovationCLI.new(input: StringIO.new("question\n"), output: output,
                      client: StubDecisionClient.new(choice: "none"), case_tool: StubCase.new).run
    assert_includes output.string, "Hiçbiri seçildi; çözüm önerilmedi."
    refute_includes output.string, "#24 Aracı uygulaması:"
  end
end

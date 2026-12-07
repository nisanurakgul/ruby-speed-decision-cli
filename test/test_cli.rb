# frozen_string_literal: true

require "minitest/autorun"
require "stringio"
require_relative "../lib/innovation_cli"

class InnovationCLITest < Minitest::Test
  class StubDecisionClient
    attr_reader :calls

    def initialize
      @calls = []
    end

    def choose(context:, question:, options:)
      @calls << { context: context, question: question, options: options }
      probabilities = options.keys.to_h { |key| [key, 1.0 / options.length] }
      { choice: options.keys.first, probabilities: probabilities }
    end
  end

  def test_prints_a_table_and_supports_multiple_scenarios
    input = StringIO.new("API yavaş\n1\n5\n1\nİkinci senaryo\n1\n1\n1\n\n")
    output = StringIO.new
    client = StubDecisionClient.new

    InnovationCLI.new(input: input, output: output, client: client).run

    assert_equal 6, client.calls.length
    assert_equal %w[parallel queue other], client.calls.fetch(2).fetch(:options).keys
    assert_includes output.string, "| Step"
    assert_includes output.string, "| Your choice"
    assert_equal 2, output.string.scan("=== KARNE ===").length
    assert_includes output.string, "150–250 ms"
  end
end

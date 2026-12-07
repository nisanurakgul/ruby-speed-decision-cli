# frozen_string_literal: true

require "minitest/autorun"
require "ostruct"
require_relative "../lib/decision_client"

class DecisionClientTest < Minitest::Test
  FakeHTTP = Class.new do
    class << self
      attr_accessor :response

      def start(*)
        yield self
      end

      def request(request)
        self.last_request = request
        response
      end

      attr_accessor :last_request
    end
  end

  def test_parses_choice_probabilities_without_network
    FakeHTTP.response = OpenStruct.new(code: "200", body: JSON.generate(
      answers: { selection: { choice: "a", probabilities: { a: 0.8, other: 0.2 } } }
    ))
    options = { "a" => "First", "other" => "Other" }
    result = DecisionClient.new(api_key: "test-only", http: FakeHTTP)
                            .choose(context: "slow", question: "pick", options: options)
    assert_equal "a", result.fetch(:choice)
    assert_equal 0.8, result.fetch(:probabilities).fetch("a")
    assert_equal "test-only", FakeHTTP.last_request["x-goog-api-key"]
  end

  def test_rejects_unknown_model_choice
    FakeHTTP.response = OpenStruct.new(code: "200", body: JSON.generate(
      answers: { selection: { choice: "unknown", probabilities: { unknown: 1.0 } } }
    ))
    error = assert_raises(RuntimeError) do
      DecisionClient.new(api_key: "x", http: FakeHTTP).choose(context: "x", question: "q", options: { "other" => "Other" })
    end
    assert_match(/unknown option/, error.message)
  end

  def test_rejects_incomplete_probability_distribution
    FakeHTTP.response = OpenStruct.new(code: "200", body: JSON.generate(
      answers: { selection: { choice: "a", probabilities: { a: 1.0 } } }
    ))
    error = assert_raises(RuntimeError) do
      DecisionClient.new(api_key: "x", http: FakeHTTP)
                    .choose(context: "x", question: "q", options: { "a" => "A", "other" => "Other" })
    end
    assert_match(/invalid probability distribution/, error.message)
  end

  def test_rejects_http_failures
    FakeHTTP.response = OpenStruct.new(code: "503", body: JSON.generate(
      error: { message: "temporarily unavailable" }
    ))
    error = assert_raises(RuntimeError) do
      DecisionClient.new(api_key: "x", http: FakeHTTP)
                    .choose(context: "x", question: "q", options: { "a" => "A", "other" => "Other" })
    end
    assert_match(/HTTP 503/, error.message)
    assert_match(/temporarily unavailable/, error.message)
  end

  def test_redacts_api_key_from_http_error_body
    FakeHTTP.response = OpenStruct.new(code: "400", body: JSON.generate(
      error: { message: "invalid request containing secret-key-value" }
    ))
    error = assert_raises(RuntimeError) do
      DecisionClient.new(api_key: "secret-key-value", http: FakeHTTP)
                    .choose(context: "x", question: "q", options: { "other" => "Other" })
    end
    assert_match(/HTTP 400/, error.message)
    assert_match(/\[REDACTED\]/, error.message)
    refute_match(/secret-key-value/, error.message)
  end
end

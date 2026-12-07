# frozen_string_literal: true

require "net/http"
require "uri"
require "json"

class DecisionClient
  API_URL = "https://generativelanguage.googleapis.com/v1beta/decisions"

  def initialize(api_key: ENV.fetch("GEMINI_API_KEY"), http: Net::HTTP)
    @api_key = api_key
    @http = http
  end

  def choose(context:, question:, options:)
    uri = URI(API_URL)
    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    request["x-goog-api-key"] = @api_key
    request.body = JSON.generate(
      model: "gemini-decision-1",
      input: "User problem: #{context}",
      questions: {
        selection: {
          type: "choice",
          instructions: question,
          criteria: options
        }
      }
    )
    response = @http.start(uri.host, uri.port, use_ssl: true) do |connection|
      connection.request(request)
    end
    unless response.code.to_i.between?(200, 299)
      details = error_details(response.body)
      details = details.gsub(@api_key, "[REDACTED]") unless @api_key.empty?
      raise "Decision API returned HTTP #{response.code}: #{details}"
    end

    payload = JSON.parse(response.body)
    answer = payload.dig("answers", "selection") || payload.fetch("selection")
    choice = answer.fetch("choice")
    raise "Decision API returned an unknown option" unless options.key?(choice)

    probabilities = answer.fetch("probabilities").transform_values { |value| Float(value) }
    unless probabilities.keys.sort == options.keys.sort &&
           probabilities.values.all? { |value| value.finite? && value.between?(0.0, 1.0) } &&
           (probabilities.values.sum - 1.0).abs <= 0.02
      raise "Decision API returned an invalid probability distribution"
    end

    { choice: choice, probabilities: probabilities }
  rescue JSON::ParserError, KeyError, NoMethodError, ArgumentError, TypeError => e
    raise "Invalid Decision API response: #{e.message}"
  end

  private

  def error_details(body)
    payload = JSON.parse(body)
    if payload.is_a?(Hash) && payload.dig("error", "message").is_a?(String)
      payload.dig("error", "message")
    else
      body.to_s
    end
  rescue JSON::ParserError
    body.to_s
  end
end

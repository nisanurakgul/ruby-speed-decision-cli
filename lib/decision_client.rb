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
      raise "Decision API returned HTTP #{response.code}"
    end

    payload = JSON.parse(response.body)
    answer = payload.dig("answers", "selection") || payload.fetch("selection")
    choice = answer.fetch("choice")
    probabilities = answer.fetch("probabilities")
    raise "Decision API returned an unknown option" unless options.key?(choice)

    { choice: choice, probabilities: probabilities.transform_values(&:to_f) }
  rescue JSON::ParserError, KeyError, NoMethodError => e
    raise "Invalid Decision API response: #{e.message}"
  end
end

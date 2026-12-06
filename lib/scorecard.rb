# frozen_string_literal: true

class Scorecard
  def self.penalty(probabilities, user_choice)
    ranked = probabilities.sort_by { |_key, probability| -probability.to_f }
    top_key, top_probability = ranked.fetch(0)
    second = ranked.fetch(1, nil)
    penalty = if user_choice == top_key
                0
              elsif second && user_choice == second.fetch(0)
                1
              else
                2
              end
    { top: top_key, probability: top_probability.to_f, second: second,
      penalty: penalty }
  end

  def self.level(points)
    return "TRIZ Explorer" if points <= 1
    return "Contradiction Solver" if points <= 3

    "Innovation Engineer"
  end
end

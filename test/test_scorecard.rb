# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/scorecard"

class ScorecardTest < Minitest::Test
  def test_penalties_follow_probability_rank
    probabilities = { "a" => 0.7, "b" => 0.2, "other" => 0.1 }
    assert_equal 0, Scorecard.penalty(probabilities, "a").fetch(:penalty)
    assert_equal 1, Scorecard.penalty(probabilities, "b").fetch(:penalty)
    assert_equal 2, Scorecard.penalty(probabilities, "other").fetch(:penalty)
  end

  def test_level_boundaries
    assert_equal "TRIZ Explorer", Scorecard.level(1)
    assert_equal "Contradiction Solver", Scorecard.level(2)
    assert_equal "Innovation Engineer", Scorecard.level(4)
  end
end

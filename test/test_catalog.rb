# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/catalog"

class CatalogTest < Minitest::Test
  def test_solution_catalog_covers_matrix_and_has_fail_closed_option
    assert_equal %w[cache parallel staged abstraction queue other], Catalog::SOLUTIONS.keys
    assert_match(/No listed principle fits/, Catalog::DESCRIPTIONS.fetch("other"))
  end

  def test_every_catalog_includes_other
    [Catalog::PROBLEMS, Catalog::IMPACTS, Catalog::SOLUTIONS].each do |catalog|
      assert catalog.key?("other")
    end
  end

  def test_contradiction_matrix_returns_only_mapped_solutions_and_other
    matrix = Catalog.solutions_for("time")
    assert_equal %w[parallel queue other], matrix.keys
    assert_equal "Other / none fits", matrix.fetch("other")
    assert_raises(KeyError) { Catalog.solutions_for("unmapped") }
  end
end

# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require "fileutils"
require_relative "../lib/dependency_case"

class DependencyCaseTest < Minitest::Test
  def setup
    @case_tool = DependencyCase.new
  end

  def test_options_are_closed_set_and_include_none
    assert_equal %w[stdlib wrapper_gem vendor none], @case_tool.options.keys
  end

  def test_none_does_not_invent_a_solution
    outcome = @case_tool.report("none")
    refute outcome.fetch(:applied)
    assert_match(/Hiçbiri seçildi/, outcome.fetch(:message))
  end

  def test_other_choices_apply_only_the_adapter_plan
    outcome = @case_tool.report("wrapper_gem")
    assert outcome.fetch(:applied)
    assert_equal "wrapper_gem", outcome.fetch(:approach)
  end

  def test_lockfile_scanner_reads_dependency_names
    Dir.mktmpdir do |dir|
      lock = File.join(dir, "Gemfile.lock")
      File.write(lock, "GEM\n  specs:\n    rainbow (3.1.0)\n    rack (3.1.0)\n")
      scanner = DependencyCase.new(lock_path: lock)
      assert_equal %w[rainbow rack], scanner.lockfile_gems
    end
  end

  def test_benchmark_runs_five_comparable_samples
    result = @case_tool.benchmark
    assert_equal 5, result.fetch(:before).fetch(:samples).length
    assert_equal 5, result.fetch(:after).fetch(:samples).length
    assert_operator result.fetch(:before).fetch(:minimum), :<=, result.fetch(:before).fetch(:maximum)
    assert_operator result.fetch(:after).fetch(:minimum), :<=, result.fetch(:after).fetch(:maximum)
  end
end

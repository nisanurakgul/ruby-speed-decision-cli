# frozen_string_literal: true

module Catalog
  PROBLEMS = {
    "latency" => "Slow response time",
    "review" => "Code review bottleneck",
    "bugs" => "Frequent defects",
    "scale" => "Poor scalability",
    "duplication" => "Repeated code / maintenance burden",
    "other" => "Other / none of these"
  }.freeze

  IMPACTS = {
    "memory" => "Memory / storage use increases",
    "complexity" => "System complexity increases",
    "cost" => "Infrastructure or operating cost increases",
    "reliability" => "Reliability / safety may decrease",
    "time" => "Implementation time increases",
    "other" => "Other / no clear trade-off"
  }.freeze

  SOLUTIONS = {
    "cache" => "Caching",
    "parallel" => "Parallel processing",
    "staged" => "Staged validation / progressive checks",
    "abstraction" => "Abstraction / modular boundaries",
    "queue" => "Asynchronous queue",
    "other" => "Other / none fits"
  }.freeze

  DESCRIPTIONS = {
    "cache" => "Store reusable results to reduce repeated work.",
    "parallel" => "Run independent work at the same time.",
    "staged" => "Apply cheap checks first and deeper checks only as needed.",
    "abstraction" => "Separate changing concerns behind stable interfaces.",
    "queue" => "Move non-blocking work to an asynchronous worker.",
    "other" => "No listed principle fits; reframe or investigate the contradiction."
  }.freeze

  # A compact software-TRIZ matrix: each negative effect narrows the useful
  # principles while preserving an explicit abstention choice.
  SOLUTION_MATRIX = {
    "memory" => %w[staged cache other],
    "complexity" => %w[abstraction staged other],
    "cost" => %w[cache queue other],
    "reliability" => %w[staged abstraction other],
    "time" => %w[parallel queue other],
    "other" => %w[staged abstraction queue other]
  }.freeze

  def self.solutions_for(impact)
    SOLUTION_MATRIX.fetch(impact).to_h { |key| [key, SOLUTIONS.fetch(key)] }
  end
end

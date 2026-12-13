# frozen_string_literal: true

class ColorAdapter
  load_started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  require "rainbow"
  LOAD_TIME_MS = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - load_started_at) * 1000.0

  def initialize(enabled: true)
    @enabled = enabled
    Rainbow.enabled = enabled
  end

  def success(text)
    colorize(text, :green)
  end

  def caution(text)
    colorize(text, :yellow)
  end

  def failure(text)
    colorize(text, :red)
  end

  private

  def colorize(text, tone)
    return text unless @enabled

    case tone
    when :green then Rainbow(text).green
    when :yellow then Rainbow(text).yellow
    when :red then Rainbow(text).red
    else text
    end
  end
end

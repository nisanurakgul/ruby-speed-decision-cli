# frozen_string_literal: true

require "rainbow"

class ColorAdapter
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

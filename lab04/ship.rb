require_relative "errors"

class Ship
  attr_reader :size, :positions, :hits

  def initialize(positions)
    @positions = positions.map(&:dup).freeze
    @size = @positions.size
    @hits = []
  end

  def occupies?(row, col)
    @positions.any? { |r, c| r == row && c == col }
  end

  def register_hit(row, col)
    return :already_hit if @hits.any? { |r, c| r == row && c == col }
    return :miss unless occupies?(row, col)

    @hits << [row, col]
    sunk? ? :sunk : :hit
  end

  def hit?(row, col)
    @hits.any? { |r, c| r == row && c == col }
  end

  def sunk?
    @hits.size >= @size
  end
end

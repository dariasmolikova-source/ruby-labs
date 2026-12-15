require_relative "errors"
require_relative "ship"

class Board
  include SeaBattleConfig

  attr_reader :ships, :shots

  def initialize
    @ships = []
    @shots = Array.new(BOARD_SIZE) { Array.new(BOARD_SIZE, false) }
  end

  def place_fleet_randomly(fleet_sizes = FLEET_SIZES, max_attempts = 200)
    fleet_sizes.each do |size|
      placed = false
      attempts = 0

      until placed || attempts >= max_attempts
        attempts += 1
        orientation = [:horizontal, :vertical].sample
        coords = generate_candidate_coords(size, orientation)
        next unless coords
        next unless placement_valid?(coords)

        @ships << Ship.new(coords)
        placed = true
      end

      return false unless placed
    end

    true
  end

  def shoot(row, col)
    validate_bounds!(row, col)
    raise InvalidMoveError, "У цю клітинку вже стріляли! Оберіть іншу." if @shots[row][col]

    @shots[row][col] = true

    ship = ship_at(row, col)
    return :miss unless ship

    ship.register_hit(row, col)
  end

  def already_shot?(row, col)
    return false unless inside?(row, col)

    @shots[row][col]
  end

  def all_sunk?
    !@ships.empty? && @ships.all?(&:sunk?)
  end

  def render(reveal_ships: false)
    lines = []
    lines << "    " + COLUMNS.join(" ")
    lines << "  +" + ("-" * (BOARD_SIZE * 2 + 1)) + "+"

    (0...BOARD_SIZE).each do |r|
      row_label = format("%2d", r + 1)
      cells = (0...BOARD_SIZE).map { |c| cell_symbol(r, c, reveal_ships: reveal_ships) }
      lines << "#{row_label}| #{cells.join(" ")} |"
    end

    lines << "  +" + ("-" * (BOARD_SIZE * 2 + 1)) + "+"
    lines.join("\n")
  end

  private

  def inside?(row, col)
    row.between?(0, BOARD_SIZE - 1) && col.between?(0, BOARD_SIZE - 1)
  end

  def validate_bounds!(row, col)
    return if inside?(row, col)

    raise InvalidMoveError, "Координати виходять за межі поля 10×10 (рядок 1..10, стовпець A..J)."
  end

  def generate_candidate_coords(size, orientation)
    if orientation == :horizontal
      row = rand(0...BOARD_SIZE)
      max_start = BOARD_SIZE - size
      return nil if max_start.negative?

      start_col = rand(0..max_start)
      (0...size).map { |offset| [row, start_col + offset] }
    else
      col = rand(0...BOARD_SIZE)
      max_start = BOARD_SIZE - size
      return nil if max_start.negative?

      start_row = rand(0..max_start)
      (0...size).map { |offset| [start_row + offset, col] }
    end
  end

  def placement_valid?(coords)
    coords.all? do |r, c|
      next false unless inside?(r, c)

      ((r - 1)..(r + 1)).none? do |nr|
        ((c - 1)..(c + 1)).any? do |nc|
          inside?(nr, nc) && !ship_at(nr, nc).nil?
        end
      end
    end
  end

  def ship_at(row, col)
    @ships.find { |ship| ship.occupies?(row, col) }
  end

  def cell_symbol(row, col, reveal_ships:)
    ship = ship_at(row, col)
    shot = @shots[row][col]

    if shot
      if ship
        ship.sunk? ? CELL_SUNK : CELL_HIT
      else
        CELL_MISS
      end
    elsif reveal_ships && ship
      CELL_SHIP
    else
      CELL_UNKNOWN
    end
  end
end

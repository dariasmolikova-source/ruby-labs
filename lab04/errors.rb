module SeaBattleConfig
  BOARD_SIZE = 10
  FLEET_SIZES = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1].freeze
  COLUMNS = ("A".."J").to_a.freeze

  CELL_UNKNOWN = "."
  CELL_MISS    = "o"
  CELL_HIT     = "x"
  CELL_SUNK    = "#"
  CELL_SHIP    = "S"
end

class InvalidMoveError < StandardError; end

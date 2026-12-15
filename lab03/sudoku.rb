INITIAL_BOARD = [
  [1, 0, 3, 0],
  [0, 4, 0, 2],
  [2, 0, 4, 0],
  [0, 3, 0, 1]
].freeze

EMPTY_VALUES = [0, "."].freeze

def create_board(source)
  source.map do |row|
    row.map { |cell| EMPTY_VALUES.include?(cell) ? 0 : cell.to_i }
  end
end

def fixed_cells(source)
  fixed = Array.new(4) { Array.new(4, false) }
  (0...4).each do |r|
    (0...4).each do |c|
      val = EMPTY_VALUES.include?(source[r][c]) ? 0 : source[r][c].to_i
      fixed[r][c] = (1..4).include?(val)
    end
  end
  fixed
end

def print_board(board)
  puts "\n    1 2   3 4"
  puts "  +-------+-------+"
  (0...4).each do |r|
    row_str = "#{r + 1} | "
    (0...4).each do |c|
      val = board[r][c]
      row_str += (val.zero? ? "." : val.to_s)
      row_str += " "
      row_str += "| " if c == 1
    end
    puts row_str.rstrip
    puts "  +-------+-------+" if r == 1
  end
  puts "  +-------+-------+"
  puts
end

def valid_move?(board, row, col, num)
  return false unless (0...4).cover?(row) && (0...4).cover?(col)
  return false unless (1..4).cover?(num)

  (0...4).each do |c|
    next if c == col
    return false if board[row][c] == num
  end

  # 2. Перевірка стовпця
  (0...4).each do |r|
    next if r == row
    return false if board[r][col] == num
  end

  # 3. Перевірка блоку 2x2
  box_r = (row / 2) * 2
  box_c = (col / 2) * 2
  (box_r...(box_r + 2)).each do |r|
    (box_c...(box_c + 2)).each do |c|
      next if r == row && c == col
      return false if board[r][c] == num
    end
  end

  true
end

def board_solved?(board)
  (0...4).each do |r|
    (0...4).each do |c|
      val = board[r][c]
      return false unless (1..4).cover?(val)
      return false unless valid_move?(board, r, c, val)
    end
  end
  true
end

def parse_input(line)
  parts = line.strip.split(/[,\s]+/)
  return nil unless parts.size == 3
  return nil unless parts.all? { |p| p.match?(/\A[1-4]\z/) }

  parts.map(&:to_i)
end

def play_sudoku
  board = create_board(INITIAL_BOARD)
  fixed = fixed_cells(INITIAL_BOARD)

  puts "=== Гра «Судоку» 4×4 ==="
  puts "Введіть: <рядок> <стовпець> <число (1..4)>, наприклад: 1 2 2"
  puts "Або введіть 'q' / 'exit' для дострокового завершення гри."

  loop do
    print_board(board)
    print "Ваш хід: "
    input = gets
    break if input.nil?

    cmd = input.strip.downcase
    if %w[q quit exit].include?(cmd)
      puts "Гру завершено достроково. До зустрічі!"
      break
    end

    parsed = parse_input(cmd)
    unless parsed
      puts "Помилка: введіть три числа від 1 до 4 (рядок, стовпець, число) або 'exit'."
      next
    end

    r = parsed[0] - 1
    c = parsed[1] - 1
    num = parsed[2]

    if fixed[r][c]
      puts "Помилка: цю клітинку заповнено на старті, змінювати її не можна!"
      next
    end

    unless valid_move?(board, r, c, num)
      puts "Помилка: число #{num} порушує правила рядка, стовпця або блоку 2×2."
      next
    end

    board[r][c] = num

    if board_solved?(board)
      print_board(board)
      puts "Вітаємо! Ви правильно заповнили все поле 4×4 та перемогли!"
      break
    end
  end
end

play_sudoku if __FILE__ == $PROGRAM_NAME

# encoding: utf-8

RAISIN_CHARS = ["o", "о"].freeze

def raisin?(ch)
  RAISIN_CHARS.include?(ch)
end

def count_raisins(grid, r1, c1, r2, c2)
  count = 0
  (r1..r2).each do |r|
    (c1..c2).each do |c|
      count += 1 if raisin?(grid[r][c])
    end
  end
  count
end

def can_place?(used, r1, c1, r2, c2)
  (r1..r2).all? do |r|
    (c1..c2).all? { |c| !used[r][c] }
  end
end

def set_used!(used, r1, c1, r2, c2, value)
  (r1..r2).each do |r|
    (c1..c2).each do |c|
      used[r][c] = value
    end
  end
end

def extract_piece(grid, r1, c1, r2, c2)
  (r1..r2).map { |r| grid[r][c1..c2] }.join("\n")
end

def find_first_empty(used, height, width)
  (0...height).each do |r|
    (0...width).each do |c|
      return [r, c] unless used[r][c]
    end
  end
  nil
end

def cut_cake(cake)
  grid = cake.strip.lines.map(&:chomp)
  return [] if grid.empty? || grid[0].empty?

  height = grid.size
  width = grid[0].size
  total_raisins = count_raisins(grid, 0, 0, height - 1, width - 1)

  return [] if total_raisins <= 1 || total_raisins >= 10
  return [] if (height * width) % total_raisins != 0

  piece_area = (height * width) / total_raisins

  # Усі можливі пари (висота, ширина) прямокутника потрібної площі
  # Сортуємо за спаданням ширини, щоб першими розглядалися ширші шматки
  dimensions = []
  (1..height).each do |ph|
    next if piece_area % ph != 0

    pw = piece_area / ph
    dimensions << [ph, pw] if pw >= 1 && pw <= width
  end
  dimensions.sort_by! { |_ph, pw| -pw }

  used = Array.new(height) { Array.new(width, false) }
  solutions = []

  backtrack = lambda do |current_pieces|
    empty_cell = find_first_empty(used, height, width)
    if empty_cell.nil?
      solutions << current_pieces.dup
      return
    end

    r, c = empty_cell

    dimensions.each do |ph, pw|
      r2 = r + ph - 1
      c2 = c + pw - 1
      next if r2 >= height || c2 >= width
      next unless can_place?(used, r, c, r2, c2)
      next unless count_raisins(grid, r, c, r2, c2) == 1

      set_used!(used, r, c, r2, c2, true)
      current_pieces << extract_piece(grid, r, c, r2, c2)

      backtrack.call(current_pieces)

      current_pieces.pop
      set_used!(used, r, c, r2, c2, false)
    end
  end

  backtrack.call([])
  return [] if solutions.empty?

  # Обираємо рішення з найбільшою шириною першого елемента масиву
  solutions.max_by { |sol| sol.first.lines.first.to_s.chomp.length }
end

# --- Перевірка на прикладах з умови ---

cake1 = <<~CAKE
  ........
  ..o.....
  ...o....
  ........
CAKE

cake2 = <<~CAKE
  .о......
  ......о.
  ....о...
  ..о.....
CAKE

cake3 = <<~CAKE
  .о.о....
  ........
  ....о...
  ........
  .....о..
  ........
CAKE

[cake1, cake2, cake3].each_with_index do |c, idx|
  puts "=== Приклад #{idx + 1} ==="
  result = cut_cake(c)
  puts "["
  result.each_with_index do |piece, p_idx|
    puts piece
    puts "," if p_idx < result.size - 1
  end
  puts "]\n\n"
end

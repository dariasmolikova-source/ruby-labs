require_relative "errors"
require_relative "board"

class Game
  include SeaBattleConfig

  attr_reader :wins, :losses

  def initialize
    @wins = 0
    @losses = 0
  end

  def run
    puts "=== Консольна гра «Морський бій» ==="

    loop do
      print_menu
      print "Оберіть пункт меню: "
      choice = gets
      break if choice.nil?

      case choice.strip
      when "1"
        play_round
      when "2"
        print_rules
      when "3"
        puts "Дякуємо за гру! Фінальна статистика — Перемоги: #{@wins}, Поразки: #{@losses}."
        break
      else
        puts "Помилка: оберіть пункт 1, 2 або 3."
      end
    end
  end

  private

  def print_menu
    puts "\n--- Меню ---"
    puts "1. Почати нову гру"
    puts "2. Переглянути правила"
    puts "3. Вихід із програми"
    puts "Статистика: Перемоги — #{@wins} | Поразки — #{@losses}"
  end

  def print_rules
    puts "\n=== Правила гри «Морський бій» ==="
    puts "- Поле має розмір #{BOARD_SIZE}×#{BOARD_SIZE}: стовпці A..J, рядки 1..10."
    puts "- Флот кожного гравця: 1 корабель на 4 клітинки, 2 — на 3, 3 — на 2, 4 — на 1."
    puts "- Кораблі не можуть перетинатися або торкатися один одного навіть по діагоналі."
    puts "- Формат пострілу: літера і число, наприклад B5 або j10."
    puts "- Позначення на полі: '.' — невідомо, '#{CELL_MISS}' — промах, '#{CELL_HIT}' — влучання, '#{CELL_SUNK}' — корабель знищено, '#{CELL_SHIP}' — ваш корабель."
    puts "- Перемагає той, хто першим потопить усі кораблі суперника."
  end

  def play_round
    player_board = Board.new
    computer_board = Board.new

    unless player_board.place_fleet_randomly && computer_board.place_fleet_randomly
      puts "Не вдалося коректно розставити флот. Спробуйте ще раз."
      return
    end

    computer_targets = all_coordinates.shuffle
    player_turn = true

    puts "\nНова гра розпочалася! Ваш флот розставлено автоматично."

    loop do
      render_boards(player_board, computer_board)

      if player_turn
        begin
          print "Ваш постріл (наприклад, A1 або E7): "
          input = gets
          return if input.nil?

          row, col = parse_coordinate(input)
          result = computer_board.shoot(row, col)
          announce_shot(actor: "Ви", row: row, col: col, result: result)

          if computer_board.all_sunk?
            render_boards(player_board, computer_board)
            @wins += 1
            puts "Вітаємо! Ви знищили весь флот комп'ютера та перемогли!"
            break
          end

          player_turn = (result != :miss)
        rescue InvalidMoveError => e
          puts "Помилка ходу: #{e.message}"
        rescue StandardError => e
          puts "Неочікувана помилка введення: #{e.message}. Спробуйте ще раз."
        end
      else
        row, col = computer_targets.pop
        break if row.nil?

        result = player_board.shoot(row, col)
        announce_shot(actor: "Комп'ютер", row: row, col: col, result: result)

        if player_board.all_sunk?
          render_boards(player_board, computer_board)
          @losses += 1
          puts "Комп'ютер знищив увесь ваш флот. Цього разу поразка!"
          break
        end

        player_turn = (result == :miss)
      end
    end
  end

  def render_boards(player_board, computer_board)
    puts "\n--- Поле комп'ютера (цілі) ---"
    puts computer_board.render(reveal_ships: false)
    puts "\n--- Ваше поле ---"
    puts player_board.render(reveal_ships: true)
  end

  def parse_coordinate(raw_input)
    cleaned = raw_input.to_s.strip.upcase
    match = cleaned.match(/\A([A-J])\s*[-]?\s*(10|[1-9])\z/)
    unless match
      raise InvalidMoveError, "Некоректний формат координат '#{raw_input.strip}'. Введіть літеру A..J і число 1..10 (наприклад, B4)."
    end

    col = COLUMNS.index(match[1])
    row = match[2].to_i - 1
    [row, col]
  end

  def announce_shot(actor:, row:, col:, result:)
    coord_label = "#{COLUMNS[col]}#{row + 1}"
    case result
    when :miss
      puts "#{actor} вистрілили в #{coord_label} — промах."
    when :hit
      puts "#{actor} вистрілили в #{coord_label} — влучання!"
    when :sunk
      puts "#{actor} вистрілили в #{coord_label} — корабель знищено!"
    end
  end

  def all_coordinates
    coords = []
    (0...BOARD_SIZE).each do |r|
      (0...BOARD_SIZE).each do |c|
        coords << [r, c]
      end
    end
    coords
  end
end

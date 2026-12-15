MOVES = {
  "1" => "камінь",
  "камінь" => "камінь",
  "2" => "ножиці",
  "ножиці" => "ножиці",
  "3" => "папір",
  "папір" => "папір"
}.freeze

WINNING_MOVES = {
  "камінь" => "ножиці",
  "ножиці" => "папір",
  "папір" => "камінь"
}.freeze

def normalize_input(str)
  return nil if str.nil?

  str.encode("UTF-8", invalid: :replace, undef: :replace, replace: "")
     .downcase
     .strip
end

def print_rps_stats(stats)
  puts "--- Поточна статистика ---"
  puts "Зіграно раундів: #{stats[:rounds]}"
  puts "Перемог користувача: #{stats[:user_wins]}"
  puts "Перемог комп'ютера: #{stats[:computer_wins]}"
  puts "Нічиїх: #{stats[:draws]}"
  puts "--------------------------"
end

def play_rock_paper_scissors
  unique_choices = WINNING_MOVES.keys
  stats = {
    rounds: 0,
    user_wins: 0,
    computer_wins: 0,
    draws: 0
  }

  puts "\n=== Гра: Камінь, ножиці, папір ==="
  puts "Введіть: 1 (камінь), 2 (ножиці) або 3 (папір) (або 'вихід' для завершення)."

  loop do
    print "\nВаш вибір: "
    raw = normalize_input(gets&.chomp)
    break if raw.nil? || %w[вихід exit q 0].include?(raw)

    user_choice = MOVES[raw]
    unless user_choice
      puts "Некоректний вибір. Введіть 1 (камінь), 2 (ножиці) або 3 (папір)."
      next
    end

    computer_choice = unique_choices.sample
    puts "Вибір комп'ютера: #{computer_choice.capitalize}"

    stats[:rounds] += 1

    if user_choice == computer_choice
      stats[:draws] += 1
      puts "Нічия!"
    elsif WINNING_MOVES[user_choice] == computer_choice
      stats[:user_wins] += 1
      puts "Ви перемогли!"
    else
      stats[:computer_wins] += 1
      puts "Комп'ютер переміг!"
    end

    print_rps_stats(stats)
  end

  puts "\nГру завершено. Підсумкова статистика:"
  print_rps_stats(stats)
end

play_rock_paper_scissors

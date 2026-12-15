def play_game
  secret_number = rand(1..100)
  attempts = 0

  puts "\n=== Гра: Вгадай число (від 1 до 100) ==="

  loop do
    print "Ваше припущення: "
    raw_input = gets&.chomp

    unless raw_input&.match?(/\A-?\d+\z/)
      puts "Будь ласка, введіть ціле число від 1 до 100."
      next
    end

    guess = raw_input.to_i
    attempts += 1

    if guess < secret_number
      puts "більше"
    elsif guess > secret_number
      puts "менше"
    else
      puts "вгадано! Ви вгадали число #{secret_number} за #{attempts} спроб(и)."
      break
    end
  end
end

play_game

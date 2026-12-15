require_relative "errors"
require_relative "ship"
require_relative "board"
require_relative "game"

begin
  Game.new.run
rescue Interrupt
  puts "\nРоботу програми перервано користувачем. До зустрічі!"
rescue StandardError => e
  puts "\nВиникла критична помилка: #{e.message}"
end

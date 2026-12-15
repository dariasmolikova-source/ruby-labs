require_relative "errors"
require_relative "expense"
require_relative "storage"
require_relative "tracker"
require_relative "cli"

begin
  tracker = ExpenseTracker.new
  ExpenseCLI.new(tracker).run
rescue StorageError => е
  warn "Помилка сховища даних: #{e.message}"
  warn "Роботу завершено без змін і перезаписування файла."
  exit(1)
rescue Interrupt
  puts "\nРоботу програми перервано користувачем. До зустрічі!"
rescue StandardError => e
  warn "\nКритична помилка: #{e.message}"
  exit(1)
end

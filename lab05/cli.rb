require_relative "errors"
require_relative "tracker"

class ExpenseCLI
  include ExpenseConfig

  def initialize(tracker)
    @tracker = tracker
  end

  def run
    puts "=== Консольний трекер витрат (ExpenseTracker) ==="

    loop do
      print_menu
      print "Оберіть дію (1-7): "
      raw_choice = gets
      break if raw_choice.nil?

      case raw_choice.strip
      when "1"
        handle_add
      when "2"
        handle_list_all
      when "3"
        handle_filter
      when "4"
        handle_delete
      when "5"
        handle_statistics
      when "6"
        handle_import
      when "7"
        puts "Роботу завершено. До зустрічі!"
        break
      else
        puts "Помилка: невідома команда '#{raw_choice.strip}'. Оберіть пункт від 1 до 7."
      end
    end
  end

  private

  def print_menu
    puts "\n--- Головне меню ---"
    puts "1. Додати витрату"
    puts "2. Переглянути всі витрати"
    puts "3. Фільтрація за категорією та періодом"
    puts "4. Видалити витрату за ID"
    puts "5. Переглянути статистику"
    puts "6. Імпортувати витрати з JSON-файла"
    puts "7. Завершити роботу"
  end

  def handle_add
    puts "\n--- Додавання витрати ---"
    print "Дата (YYYY-MM-DD): "
    date_str = gets
    return if date_str.nil?

    print "Сума в копійках (додатне ціле число, наприклад 12550): "
    amount_str = gets
    return if amount_str.nil?
    amount_kopecks = parse_positive_integer(amount_str, "Сума в копійках")

    print "Категорія (#{CATEGORIES.join(', ')}): "
    category_str = gets
    return if category_str.nil?

    print "Опис (до #{MAX_DESCRIPTION_LENGTH} символів): "
    desc_str = gets
    return if desc_str.nil?

    created = @tracker.add_expense(
      date: date_str,
      amount_in_kopecks: amount_kopecks,
      category: category_str,
      description: desc_str
    )
    puts "Витрату додано та збережено (ID: #{created.id}, сума: #{created.formatted_amount})."
  rescue ValidationError => e
    puts "Помилка валідації: #{e.message} Повернення до меню."
  rescue StorageError => e
    puts "УВАГА! Витрату НЕ збережено у файл: #{e.message} Дані повернуто до попереднього стану."
  end

  def handle_list_all
    puts "\n--- Усі витрати ---"
    print_expenses_table(@tracker.expenses)
  end

  def handle_filter
    puts "\n--- Фільтрація витрат ---"
    print "Категорія (Enter — усі категорії; доступні: #{CATEGORIES.join(', ')}): "
    cat_input = gets
    return if cat_input.nil?
    category = cat_input.strip.empty? ? nil : cat_input.strip

    print "Дата початку періоду YYYY-MM-DD (Enter — без обмеження зліва): "
    from_input = gets
    return if from_input.nil?
    from_date = from_input.strip.empty? ? nil : from_input.strip

    print "Дата кінця періоду YYYY-MM-DD (Enter — без обмеження справа): "
    to_input = gets
    return if to_input.nil?
    to_date = to_input.strip.empty? ? nil : to_input.strip

    filtered = @tracker.filter_expenses(category: category, from_date: from_date, to_date: to_date)
    puts "\n--- Результат фільтрації (#{filtered.size}) ---"
    print_expenses_table(filtered)
  rescue ValidationError => e
    puts "Помилка фільтрації: #{e.message} Повернення до меню."
  end

  def handle_delete
    puts "\n--- Видалення витрати ---"
    print "Введіть ID витрати для видалення: "
    id_input = gets
    return if id_input.nil?

    expense_id = parse_positive_integer(id_input, "ID витрати")
    target = @tracker.find_by_id(expense_id)
    unless target
      puts "Витрату з ID #{expense_id} не знайдено. Повернення до меню."
      return
    end

    puts "Знайдено запис: [ID: #{target.id}] #{target.date} | #{target.category} | #{target.formatted_amount} | #{target.description}"
    print "Підтвердити видалення? (y/n): "
    confirm = gets
    return if confirm.nil?

    unless %w[y yes т так].include?(confirm.strip.downcase)
      puts "Видалення скасовано."
      return
    end

    deleted = @tracker.delete_expense(expense_id)
    puts "Витрату з ID #{deleted.id} видалено та зміни збережено."
  rescue ValidationError => e
    puts "Помилка: #{e.message} Повернення до меню."
  rescue StorageError => e
    puts "УВАГА! Видалення НЕ збережено у файл: #{e.message} Дані повернуто до попереднього стану."
  end

  def handle_statistics
    stats = @tracker.statistics
    puts "\n--- Статистика витрат ---"
    puts "Кількість записів: #{stats[:total_count]}"
    puts "Загальна сума витрат: #{ExpenseTracker.format_kopecks(stats[:total_kopecks])}"
    puts "\nРозподіл за категоріями:"
    puts format("%-15s | %8s | %14s | %8s", "Категорія", "Записів", "Сума", "Частка")
    puts "-" * 55

    stats[:by_category].each do |cat, info|
      amount_str = ExpenseTracker.format_kopecks(info[:total_kopecks])
      share_str = format("%.1f%%", info[:share_percent])
      puts format("%-15s | %8d | %14s | %8s", cat, info[:count], amount_str, share_str)
    end
  end

  def handle_import
    puts "\n--- Імпорт витрат із JSON-файла ---"
    print "Введіть шлях до JSON-файлу: "
    path_input = gets
    return if path_input.nil?

    imported_count = @tracker.import_from_file(path_input)
    puts "Успішно імпортовано та збережено записів: #{imported_count}."
  rescue ValidationError => e
    puts "Помилка імпорту: #{e.message} Повернення до меню."
  rescue StorageError => e
    puts "УВАГА! Імпорт НЕ збережено у файл: #{e.message} Дані повернуто до попереднього стану."
  end

  def print_expenses_table(items)
    if items.empty?
      puts "Записів не знайдено."
      return
    end

    puts format("%-4s | %-10s | %-13s | %-14s | %-30s", "ID", "Дата", "Категорія", "Сума", "Опис")
    puts "-" * 83

    items.each do |exp|
      desc = exp.description.length > 30 ? "#{exp.description[0, 27]}..." : exp.description
      puts format(
        "%-4d | %-10s | %-13s | %14s | %-30s",
        exp.id,
        exp.date,
        exp.category,
        exp.formatted_amount,
        desc
      )
    end
  end

  def parse_positive_integer(raw_input, field_name)
    cleaned = raw_input.to_s.strip
    unless cleaned.match?(/\A[1-9]\d*\z/)
      raise ValidationError, "#{field_name} має бути додатним цілим числом."
    end

    cleaned.to_i
  end
end

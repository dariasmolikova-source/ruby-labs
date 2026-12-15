require "json"
require_relative "errors"
require_relative "expense"

class JsonStorage
  include ExpenseConfig

  attr_reader :file_path

  def initialize(file_path = DEFAULT_DATA_FILE)
    @file_path = File.expand_path(file_path)
  end

  def load_expenses
    return [] unless File.exist?(@file_path)

    raw = File.read(@file_path, encoding: "utf-8")
    raise StorageError, "Файл даних '#{@file_path}' порожній. Запуск скасовано без перезаписування." if raw.strip.empty?

    parsed = JSON.parse(raw)
    unless parsed.is_a?(Array)
      raise StorageError, "Файл даних '#{@file_path}' має містити JSON-масив записів. Запуск скасовано без перезаписування."
    end

    seen_ids = {}
    parsed.each_with_index do |item, index|
      expense = Expense.from_h(item)
      if seen_ids[expense.id]
        raise StorageError, "Дублікат ID #{expense.id} у файлі даних (елемент ##{index + 1}). Запуск скасовано без перезаписування."
      end
      seen_ids[expense.id] = true
    end

    parsed.map { |item| Expense.from_h(item) }
  rescue JSON::ParserError => e
    raise StorageError, "Файл даних '#{@file_path}' пошкоджено (#{e.message}). Запуск скасовано без перезаписування."
  rescue SystemCallError, IOError => e
    raise StorageError, "Не вдалося прочитати файл даних '#{@file_path}': #{e.message}."
  end

  def save_expenses(expenses)
    payload = JSON.pretty_generate(expenses.map(&:to_h))
    dir = File.dirname(@file_path)
    FileUtils.mkdir_p(dir) unless Dir.exist?(dir)

    temp_path = File.join(dir, ".#{File.basename(@file_path)}.tmp.#{Process.pid}.#{rand(10_000)}")
    File.write(temp_path, payload, mode: "wb", encoding: "utf-8")
    File.rename(temp_path, @file_path)
    true
  rescue SystemCallError, IOError, JSON::Error => e
    File.delete(temp_path) if defined?(temp_path) && temp_path && File.exist?(temp_path)
    raise StorageError, "Не вдалося зберегти дані у '#{@file_path}': #{e.message}."
  end

  def read_import_file(import_path)
    expanded = File.expand_path(import_path.to_s.strip)
    raise ValidationError, "Шлях до файлу імпорту не може бути порожнім." if import_path.to_s.strip.empty?
    raise ValidationError, "Файл імпорту '#{expanded}' не знайдено." unless File.exist?(expanded)
    raise ValidationError, "Шлях '#{expanded}' веде до директорії, а не до файлу." if File.directory?(expanded)

    raw = File.read(expanded, encoding: "utf-8")
    raise ValidationError, "Файл імпорту '#{expanded}' порожній." if raw.strip.empty?

    parsed = JSON.parse(raw)
    unless parsed.is_a?(Array)
      raise ValidationError, "Файл імпорту має містити JSON-масив записів витрат."
    end

    parsed.each_with_index.map do |item, idx|
      raise ValidationError, "Елемент ##{idx + 1} у файлі імпорту має бути об'єктом." unless item.is_a?(Hash)

      normalized = {
        "id" => 1, # тимчасовий коректний ID; Tracker призначить новий унікальний ID без конфліктів
        "date" => fetch_key(item, "date"),
        "amount_in_kopecks" => fetch_key(item, "amount_in_kopecks"),
        "category" => fetch_key(item, "category"),
        "description" => fetch_key(item, "description")
      }
      Expense.from_h(normalized)
    end
  rescue JSON::ParserError => e
    raise ValidationError, "Некоректний JSON у файлі імпорту: #{e.message}."
  rescue SystemCallError, IOError => e
    raise ValidationError, "Помилка читання файлу імпорту: #{e.message}."
  end

  private

  def fetch_key(hash, key_str)
    hash.key?(key_str) ? hash[key_str] : hash[key_str.to_sym]
  end
end

require "date"
require_relative "errors"
require_relative "expense"
require_relative "storage"

class ExpenseTracker
  include ExpenseConfig

  attr_reader :expenses, :storage

  def initialize(storage = JsonStorage.new)
    @storage = storage
    @expenses = @storage.load_expenses
  end

  def add_expense(date:, amount_in_kopecks:, category:, description:)
    expense = Expense.new(
      id: next_id,
      date: date,
      amount_in_kopecks: amount_in_kopecks,
      category: category,
      description: description
    )

    mutate_and_persist! do |working_list|
      working_list << expense
    end

    expense
  end

  def find_by_id(id)
    @expenses.find { |item| item.id == id }
  end

  def delete_expense(id)
    target = find_by_id(id)
    raise ValidationError, "Витрату з ID #{id} не знайдено." unless target

    mutate_and_persist! do |working_list|
      working_list.reject! { |item| item.id == id }
    end

    target
  end

  def filter_expenses(category: nil, from_date: nil, to_date: nil)
    parsed_from = from_date ? parse_filter_date(from_date, "початку періоду") : nil
    parsed_to   = to_date ? parse_filter_date(to_date, "кінця періоду") : nil

    if parsed_from && parsed_to && parsed_from > parsed_to
      raise ValidationError, "Дата початку періоду (#{from_date}) не може бути пізнішою за дату кінця (#{to_date})."
    end

    normalized_category = nil
    if category && !category.strip.empty?
      normalized_category = category.strip.downcase
      unless CATEGORIES.include?(normalized_category)
        raise ValidationError, "Невідома категорія '#{category}'. Доступні: #{CATEGORIES.join(', ')}."
      end
    end

    @expenses.select do |item|
      item_date = Date.strptime(item.date, "%Y-%m-%d")
      cat_ok  = normalized_category.nil? || item.category == normalized_category
      from_ok = parsed_from.nil? || item_date >= parsed_from
      to_ok   = parsed_to.nil? || item_date <= parsed_to
      cat_ok && from_ok && to_ok
    end
  end

  def import_from_file(import_path)
    imported_raw = @storage.read_import_file(import_path)
    current_max_id = max_existing_id

    prepared = imported_raw.each_with_index.map do |item, index|
      Expense.new(
        id: current_max_id + index + 1,
        date: item.date,
        amount_in_kopecks: item.amount_in_kopecks,
        category: item.category,
        description: item.description
      )
    end

    mutate_and_persist! do |working_list|
      working_list.concat(prepared)
    end

    prepared.size
  end

  def statistics
    total_kopecks = @expenses.sum(&:amount_in_kopecks)
    count = @expenses.size

    by_category = CATEGORIES.each_with_object({}) do |cat, acc|
      cat_items = @expenses.select { |e| e.category == cat }
      cat_sum = cat_items.sum(&:amount_in_kopecks)
      share = total_kopecks.positive? ? ((cat_sum.to_f / total_kopecks) * 100.0) : 0.0
      acc[cat] = {
        count: cat_items.size,
        total_kopecks: cat_sum,
        share_percent: share
      }
    end

    {
      total_count: count,
      total_kopecks: total_kopecks,
      by_category: by_category
    }
  end

  def self.format_kopecks(kopecks)
    sign = kopecks.negative? ? "-" : ""
    abs_val = kopecks.abs
    "#{sign}#{abs_val / 100}.#{format('%02d', abs_val % 100)} грн"
  end

  private

  def next_id
    max_existing_id + 1
  end

  def max_existing_id
    @expenses.map(&:id).max || 0
  end

  def parse_filter_date(raw_value, label)
    trimmed = raw_value.to_s.strip
    raise ValidationError, "Некоректний формат дати #{label}: '#{raw_value}'. Використовуйте YYYY-MM-DD." unless trimmed.match?(/\A\d{4}-\d{2}-\d{2}\z/)

    parsed = Date.strptime(trimmed, "%Y-%m-%d")
    raise ValidationError, "Неіснуюча дата #{label}: '#{raw_value}'." unless parsed.strftime("%Y-%m-%d") == trimmed

    parsed
  rescue Date::Error
    raise ValidationError, "Некоректна дата #{label}: '#{raw_value}'."
  end

  def mutate_and_persist!
    snapshot = @expenses.dup
    candidate = @expenses.dup
    yield(candidate)

    @storage.save_expenses(candidate)
    @expenses = candidate
  rescue StorageError
    @expenses = snapshot
    raise
  end
end

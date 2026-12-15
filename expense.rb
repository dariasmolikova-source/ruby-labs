# encoding: utf-8

require "date"
require_relative "errors"

class Expense
  include ExpenseConfig

  attr_reader :id, :date, :amount_in_kopecks, :category, :description

  def initialize(id:, date:, amount_in_kopecks:, category:, description:)
    @id = validate_id(id)
    @date = validate_date(date)
    @amount_in_kopecks = validate_amount(amount_in_kopecks)
    @category = validate_category(category)
    @description = validate_description(description)
    freeze
  end

  def self.from_h(data)
    raise ValidationError, "Запис витрати має бути об'єктом (Hash)." unless data.is_a?(Hash)

    required_keys = %w[id date amount_in_kopecks category description]
    missing = required_keys.reject { |k| data.key?(k) || data.key?(k.to_sym) }
    unless missing.empty?
      raise ValidationError, "Відсутні обов'язкові поля витрати: #{missing.join(', ')}."
    end

    new(
      id: fetch_key(data, "id"),
      date: fetch_key(data, "date"),
      amount_in_kopecks: fetch_key(data, "amount_in_kopecks"),
      category: fetch_key(data, "category"),
      description: fetch_key(data, "description")
    )
  end

  def to_h
    {
      "id" => @id,
      "date" => @date,
      "amount_in_kopecks" => @amount_in_kopecks,
      "category" => @category,
      "description" => @description
    }
  end

  def formatted_amount
    sign = @amount_in_kopecks.negative? ? "-" : ""
    abs_kopecks = @amount_in_kopecks.abs
    uah = abs_kopecks / 100
    kop = abs_kopecks % 100
    "#{sign}#{uah}.#{format('%02d', kop)} грн"
  end

  private

  def self.fetch_key(hash, key_str)
    hash.key?(key_str) ? hash[key_str] : hash[key_str.to_sym]
  end

  def validate_id(value)
    unless value.is_a?(Integer) && !value.is_a?(FalseClass) && !value.is_a?(TrueClass) && value.positive?
      raise ValidationError, "ID витрати має бути додатним цілим числом."
    end

    value
  end

  def validate_date(value)
    unless value.is_a?(String)
      raise ValidationError, "Дата має бути рядком у форматі YYYY-MM-DD."
    end

    trimmed = value.strip
    unless trimmed.match?(/\A\d{4}-\d{2}-\d{2}\z/)
      raise ValidationError, "Некоректний формат дати '#{value}'. Очікується YYYY-MM-DD."
    end

    parsed = Date.strptime(trimmed, "%Y-%m-%d")
    unless parsed.strftime("%Y-%m-%d") == trimmed
      raise ValidationError, "Неіснуюча календарна дата '#{value}'."
    end

    trimmed
  rescue Date::Error
    raise ValidationError, "Некоректна календарна дата '#{value}'."
  end

  def validate_amount(value)
    unless value.is_a?(Integer) && !value.is_a?(FalseClass) && !value.is_a?(TrueClass) && value.positive?
      raise ValidationError, "Сума в копійках має бути додатним цілим числом."
    end

    value
  end

  def validate_category(value)
    unless value.is_a?(String)
      raise ValidationError, "Категорія має бути рядком."
    end

    normalized = value.strip.downcase
    unless CATEGORIES.include?(normalized)
      raise ValidationError, "Недопустима категорія '#{value}'. Доступні: #{CATEGORIES.join(', ')}."
    end

    normalized
  end

  def validate_description(value)
    unless value.is_a?(String)
      raise ValidationError, "Опис має бути рядком."
    end

    cleaned = value.strip
    if cleaned.empty?
      raise ValidationError, "Опис не може бути порожнім."
    end

    if cleaned.length > MAX_DESCRIPTION_LENGTH
      raise ValidationError, "Опис не може перевищувати #{MAX_DESCRIPTION_LENGTH} символів."
    end

    cleaned
  end
end

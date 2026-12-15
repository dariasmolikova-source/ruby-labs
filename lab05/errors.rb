module ExpenseConfig
  CATEGORIES = %w[food transport study entertainment other].freeze
  MAX_DESCRIPTION_LENGTH = 200
  DEFAULT_DATA_FILE = File.expand_path("expenses.json", __dir__).freeze
end

class ValidationError < StandardError; end
class StorageError < StandardError; end

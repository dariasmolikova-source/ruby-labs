def word_stats(text)
  words = text.to_s.scan(/[[:alnum:]_-]+/)

  total_words = words.size
  longest_word = words.max_by(&:length)
  unique_count = words.map(&:downcase).uniq.size

  {
    total: total_words,
    longest: longest_word,
    unique: unique_count
  }
end

print "Введіть рядок тексту: "
input_text = gets&.chomp.to_s

stats = word_stats(input_text)
puts "→ #{stats[:total]} слів, найдовше: #{stats[:longest] || 'немає'}, унікальних: #{stats[:unique]}"

def word_stats(text)
  words = text.split(/\s+/)                   
  count = words.length                        
  longest = words.max_by { |w| w.length }     

  unique_count = words.map(&:downcase).uniq.count  

  return count, longest, unique_count
end

text = "Ruby is fun and ruby is powerful"
count, longest, unique = word_stats(text)

puts "#{count} слів, найдовше: #{longest}, унікальних: #{unique}"
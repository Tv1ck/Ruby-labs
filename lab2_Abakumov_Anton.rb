def play_game
  number   = rand(1..100)     
  attempts = 0                

  puts "Я загадав число від 1 до 100. Спробуй вгадати!"

  loop do
    print "Введи число: "
    input = gets

    break if input.nil?

    guess = input.to_i
    attempts += 1

    if guess < number
      puts "Більше"
    elsif guess > number
      puts "Менше"
    else
      puts "Вгадано! Це було число #{number}."
      puts "Кількість спроб: #{attempts}"
      break
    end
  end
end

play_game
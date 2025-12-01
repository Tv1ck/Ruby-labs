sum3 = ->(a, b, c) { a + b + c }

def curry3(fn, collected = [])
  lambda do |*args|
    total = collected.length + args.length

    if total > 3
      raise ArgumentError, "забагато аргументів: очікується 3, отримано #{total}"
    end

    if total == 3
      fn.call(*(collected + args))
    else
      curry3(fn, collected + args)
    end
  end
end

cur = curry3(sum3)

p cur.call(1).call(2).call(3)      
p cur.call(1, 2).call(3)           
p cur.call(1).call(2, 3)           
p cur.call().call(1, 2, 3)         
p cur.call(1, 2, 3)                

begin
  cur.call(1, 2, 3, 4)             
rescue ArgumentError => e
  puts e.message
end

f  = ->(a, b, c) { "#{a}-#{b}-#{c}" }
cF = curry3(f)

p cF.call('A').call('B', 'C')      

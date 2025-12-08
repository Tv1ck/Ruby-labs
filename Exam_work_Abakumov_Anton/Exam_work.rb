require 'thread'

file_name = "shared_file.txt"
mutex = Mutex.new

threads = []

3.times do |thread_index|
  threads << Thread.new do
    5.times do |line_index|
      text = "thread #{thread_index + 1}: line #{line_index + 1}\n"
      mutex.synchronize do
        File.open(file_name, "a") do |f|
          f.write(text)
        end
      end
    end
  end
end

threads.each(&:join)

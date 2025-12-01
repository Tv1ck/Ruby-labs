module CsvDiffHighlight
  module Highlight
    RESET = "\e[0m"
    RED   = "\e[31m"
    GREEN = "\e[32m"
    YELLOW= "\e[33m"

    module_function

    def color(text, code)
      "#{code}#{text}#{RESET}"
    end

    def show_diff(diff)
      puts color("=== ADDED ===", GREEN)
      diff[:added].each do |row|
        puts color(" + #{row.inspect}", GREEN)
      end
      puts if diff[:added].any?

      puts color("=== REMOVED ===", RED)
      diff[:removed].each do |row|
        puts color(" - #{row.inspect}", RED)
      end
      puts if diff[:removed].any?

      puts color("=== CHANGED ===", YELLOW)
      diff[:changed].each do |change|
        id = change[:id]
        puts color(" * id=#{id}", YELLOW)

        keys = (change[:before].keys + change[:after].keys).uniq
        keys.each do |k|
          before = change[:before][k]
          after  = change[:after][k]
          next if before == after

          puts "   #{k}: " \
               "#{color(before.inspect, RED)} -> " \
               "#{color(after.inspect, GREEN)}"
        end
      end
    end
  end
end

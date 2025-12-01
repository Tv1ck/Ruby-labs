def cut_cake(cake)
  h = cake.size
  w = cake.first.size

  raisins = []
  cake.each_with_index do |row, i|
    row.chars.each_with_index do |ch, j|
      raisins << [i, j] if ch == 'o'
    end
  end

  n = raisins.size
  raise "В торті немає родзинок" if n <= 1
  raise "Занадто багато родзинок" if n >= 10

  total_area = h * w
  raise "Неможливо порізати на однакові частини" unless total_area % n == 0
  part_area = total_area / n

  used = Array.new(h) { Array.new(w, false) }

  find_free = lambda do
    h.times do |i|
      w.times do |j|
        return [i, j] unless used[i][j]
      end
    end
    nil
  end

  dfs = lambda do |pieces|
    return pieces if pieces.size == n

    cell = find_free.call
    return nil if cell.nil?
    r0, c0 = cell

    candidates = []

    (1..h).each do |hh|
      break if r0 + hh > h
      next unless (part_area % hh).zero?
      ww = part_area / hh
      next if c0 + ww > w

      raisins_count = 0
      ok = true
      hh.times do |di|
        ww.times do |dj|
          i = r0 + di
          j = c0 + dj
          if used[i][j]
            ok = false
            break
          end
          raisins_count += 1 if cake[i][j] == 'o'
        end
        break unless ok
      end

      next unless ok && raisins_count == 1
      candidates << [hh, ww]
    end

    candidates.sort_by! { |hh, ww| pieces.empty? ? -ww : 0 }

    candidates.each do |hh, ww|
      hh.times do |di|
        ww.times do |dj|
          used[r0 + di][c0 + dj] = true
        end
      end

      part = []
      hh.times do |di|
        part << cake[r0 + di][c0, ww]
      end

      res = dfs.call(pieces + [part])
      return res if res

      hh.times do |di|
        ww.times do |dj|
          used[r0 + di][c0 + dj] = false
        end
      end
    end

    nil
  end

  result = dfs.call([])
  raise "Рішення не знайдено" unless result
  result
end

cake = [
  ".o......",
  "......o.",
  "....o...",
  "..o....."
]

parts = cut_cake(cake)

parts.each_with_index do |piece, idx|
  puts "Шматок #{idx + 1}:"
  piece.each { |row| puts row }
  puts "-" * 10
end

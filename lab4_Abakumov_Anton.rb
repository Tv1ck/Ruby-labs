require "find"
require "json"
require "digest"

def collect_files(root, ignore_dirs = [])
  files = []

  Find.find(root) do |path|
    if File.directory?(path)
      if ignore_dirs.include?(File.basename(path))
        Find.prune      
      else
        next
      end
    end

    next unless File.file?(path)

    begin
      stat = File.stat(path)
      files << {
        path: path,
        size: stat.size,
      }
    rescue Errno::EACCES
      warn "Немає доступу до файлу: #{path}"
    end
  end

  files
end

def same_file?(path1, path2, chunk_size = 64 * 1024)
  File.open(path1, "rb") do |f1|
    File.open(path2, "rb") do |f2|
      loop do
        b1 = f1.read(chunk_size)
        b2 = f2.read(chunk_size)

        return true  if b1.nil? && b2.nil?      
        return false if b1.nil? || b2.nil?      
        return false if b1 != b2
      end
    end
  end
end

def find_duplicates(files)
  duplicates = []

  # 1. Групуємо за розміром
  by_size = files.group_by { |f| f[:size] }
  by_size.each do |size, list|
    next if list.size < 2   

    # 2. Для прискорення обчислюємо хеш вмісту
    by_hash = list.group_by do |f|
      begin
        Digest::SHA256.file(f[:path]).hexdigest
      rescue Errno::EACCES
        warn "Нет доступа к файлу (hash): #{f[:path]}"
        nil
      end
    end

    by_hash.each do |digest, candidates|
      next if digest.nil? || candidates.size < 2

      # 3. Додаткова побайтова перевірка
      reference = candidates.first
      group_paths = [reference[:path]]

      candidates[1..].each do |f|
        if same_file?(reference[:path], f[:path])
          group_paths << f[:path]
        end
      end

      next if group_paths.size < 2

      duplicates << {
        size_bytes: size,
        saved_if_dedup_bytes: size * (group_paths.size - 1),
        files: group_paths
      }
    end
  end

  duplicates
end

def main
  root = ARGV[0] || "."
  ignore_dirs = %w[.git node_modules]  

  puts "Сканую каталог: #{root} ..."
  files = collect_files(root, ignore_dirs)
  puts "Знайдено файлів: #{files.size}"

  groups = find_duplicates(files)

  report = {
    scanned_files: files.size,
    groups: groups
  }

  File.write("duplicates.json", JSON.pretty_generate(report))
  puts "Готово. Звіт записано в duplicates.json"
end

main if __FILE__ == $0

require_relative "../lib/csv_diff_highlight"

if ARGV.size != 3
  warn "Usage: ruby test/demo.rb OLD.csv NEW.csv KEY_COLUMN"
  exit 1
end

old_path, new_path, key = ARGV

diff  = CsvDiffHighlight.compare_files(old_path, new_path, key: key)
patch = CsvDiffHighlight.generate_patch(diff)

CsvDiffHighlight::Highlight.show_diff(diff)

patch.write_to("patch.json")
puts
puts "Patch saved to patch.json"

require "csv"
require_relative "csv_diff_highlight/differ"
require_relative "csv_diff_highlight/highlight"
require_relative "csv_diff_highlight/patch"

module CsvDiffHighlight
  def self.compare_files(old_path, new_path, key:)
    old_rows = CSV.read(old_path, headers: true)
    new_rows = CSV.read(new_path, headers: true)

    Differ.new(old_rows, new_rows, key: key).diff
  end

  def self.generate_patch(diff)
    Patch.from_diff(diff)
  end
end

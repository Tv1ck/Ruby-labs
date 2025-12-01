require "minitest/autorun"
require "csv"
require_relative "../lib/csv_diff_highlight"

class TestDiffer < Minitest::Test
  def setup
    @old_csv = CSV.parse(<<~CSV, headers: true)
      id,name,age
      1,Alice,20
      2,Bob,30
      3,Charlie,25
    CSV

    @new_csv = CSV.parse(<<~CSV, headers: true)
      id,name,age
      1,Alice,21
      2,Bob,30
      4,Diana,19
    CSV
  end

  def test_diff_basic
    diff = CsvDiffHighlight::Differ.new(@old_csv, @new_csv, key: :id).diff

    assert_equal 1, diff[:added].size
    assert_equal "4", diff[:added].first["id"]

    assert_equal 1, diff[:removed].size
    assert_equal "3", diff[:removed].first["id"]

    assert_equal 1, diff[:changed].size
    change = diff[:changed].first
    assert_equal "1", change[:id]
    assert_equal "20", change[:before]["age"]
    assert_equal "21", change[:after]["age"]
  end
end

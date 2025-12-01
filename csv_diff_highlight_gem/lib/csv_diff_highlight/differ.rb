module CsvDiffHighlight
  class Differ
    def initialize(old_table, new_table, key:)
      @old_table = old_table
      @new_table = new_table
      @key       = key.to_s
    end

    def diff
      old_index = index_by_key(@old_table)
      new_index = index_by_key(@new_table)

      added   = []
      removed = []
      changed = []

      old_index.each do |id, old_row|
        if !new_index.key?(id)
          removed << row_to_hash(old_row)
        else
          new_row = new_index[id]
          if row_changed?(old_row, new_row)
            changed << {
              id: id,
              before: row_to_hash(old_row),
              after:  row_to_hash(new_row)
            }
          end
        end
      end

      new_index.each do |id, new_row|
        unless old_index.key?(id)
          added << row_to_hash(new_row)
        end
      end

      {
        added: added,
        removed: removed,
        changed: changed
      }
    end

    private

    def index_by_key(table)
      table.each_with_object({}) do |row, acc|
        id = row[@key]
        acc[id] = row if id 
      end
    end

    def row_to_hash(row)
      row.to_h
    end

    def row_changed?(old_row, new_row)
      old_row.to_h != new_row.to_h
    end
  end
end

require "json"

module CsvDiffHighlight
  class Patch
    attr_reader :data

    def initialize(data)
      @data = data
    end

    def self.from_diff(diff)
      new(diff)
    end

    def to_json(*_args)
      JSON.pretty_generate(@data)
    end

    def write_to(path)
      File.write(path, to_json)
    end
  end
end

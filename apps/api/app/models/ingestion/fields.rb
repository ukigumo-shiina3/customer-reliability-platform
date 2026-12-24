module Ingestion
  # Reads one JSON object strictly: a missing, unknown or badly typed field is refused,
  # because silently dropping it would make the customer's state look different from reality.
  class Fields
    MAX_STRING = 255
    MAX_TEXT = 2_000
    MAX_INTEGER = 2**31 - 1
    MAX_PROPERTIES = 30

    def self.read(value, name: "item", allowed: nil)
      invalid!("#{name} must be an object") unless value.is_a?(Hash)
      if allowed && (unknown = value.keys - allowed.map(&:to_s)).any?
        invalid!("#{name} has unknown fields: #{unknown.first(5).map { |key| key[0, 50] }.join(', ')}")
      end
      new(value)
    end

    def self.invalid!(message)
      raise InvalidItem.new("invalid", message.scrub.delete("\0"))
    end

    def initialize(values)
      @values = values
    end

    # Types: :string, :text, :integer, :time, :date, :strings, :object, :properties
    # (flat key-value pairs), or an array of the strings that are allowed.
    def fetch(name, type, required: true)
      value = @values[name.to_s]
      if value.nil?
        invalid!("#{name} is required") if required
        return
      end
      type.is_a?(Array) ? one_of(name, value, type) : send("read_#{type}", name, value)
    end

    private

    def read_string(name, value, max: MAX_STRING)
      storable = value.is_a?(String) && value.valid_encoding? && !value.include?("\0")
      invalid!("#{name} must be a string without null characters") unless storable
      invalid!("#{name} must not be blank") if value.blank?
      invalid!("#{name} must be at most #{max} characters") if value.length > max
      value
    end

    def read_text(name, value)
      read_string(name, value, max: MAX_TEXT)
    end

    def read_integer(name, value)
      return value if value.is_a?(Integer) && value.between?(0, MAX_INTEGER)

      invalid!("#{name} must be an integer from 0 to #{MAX_INTEGER}")
    end

    def read_time(name, value)
      # Without an offset the same text means different moments, which corrupts daily metrics.
      if value.is_a?(String) && value.match?(/\A\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d{1,9})?(Z|[+-]\d\d:\d\d)\z/)
        return Time.iso8601(value).utc.floor(6)
      end
      invalid!("#{name} must be an ISO 8601 time with an offset")
    rescue ArgumentError
      invalid!("#{name} is not a real time")
    end

    def read_date(name, value)
      return Date.iso8601(value) if value.is_a?(String) && value.match?(/\A\d{4}-\d\d-\d\d\z/)

      invalid!("#{name} must be a date like 2026-01-31")
    rescue Date::Error
      invalid!("#{name} is not a real date")
    end

    def read_strings(name, value)
      unless value.is_a?(Array) && value.size <= MAX_PROPERTIES
        invalid!("#{name} must be a list of at most #{MAX_PROPERTIES} strings")
      end
      value.map { |element| read_string(name, element) }.uniq
    end

    def read_object(name, value)
      value.is_a?(Hash) ? value : invalid!("#{name} must be an object")
    end

    def read_properties(name, value)
      read_object(name, value)
      invalid!("#{name} must have at most #{MAX_PROPERTIES} entries") if value.size > MAX_PROPERTIES
      value.to_h do |key, entry|
        [ read_string("#{name} key", key), read_property("#{name}.#{key[0, 50]}", entry) ]
      end
    end

    def read_property(name, value)
      case value
      when true, false then value
      when Integer then read_integer(name, value)
      else read_text(name, value)
      end
    end

    def one_of(name, value, options)
      options.include?(value) ? value : invalid!("#{name} must be one of: #{options.join(', ')}")
    end

    def invalid!(message)
      self.class.invalid!(message)
    end
  end
end

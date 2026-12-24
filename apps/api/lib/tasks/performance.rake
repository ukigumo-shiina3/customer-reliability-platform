namespace :performance do
  desc "Load TIMES times the demo data (default 20) and measure what each page asks for"
  task measure: :environment do
    require "performance"
    performance = Performance.new
    unless ENV["KEEP"]
      Demo::Loader.new.reset!
      performance.grow!(Integer(ENV.fetch("TIMES", 20)))
    end
    puts performance.sizes.map { |table, count| "#{table}: #{count}" }.join(", ")
    performance.results.each { |result| puts format("%-24s %7.0f ms %4d queries", result.name, result.milliseconds, result.queries) }
  end
end

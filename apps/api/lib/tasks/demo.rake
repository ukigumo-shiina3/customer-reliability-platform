namespace :demo do
  desc "Continue the demo customers' data up to now, as if their service had kept running"
  task catch_up: :environment do
    Demo::Loader.new.catch_up
  end

  desc "Replace the demo customers and their events with fresh ones dated relative to today"
  task reset: :environment do
    abort "Demo data is for local use and the public demo only." unless PublicDemo.demo_data_allowed?

    Demo::Loader.new.reset!
    puts "Loaded #{Event.count} events for #{CustomerAccount.count} customers."
  end
end

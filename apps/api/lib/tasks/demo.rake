namespace :demo do
  desc "Replace the demo customers and their events with fresh ones dated relative to today"
  task reset: :environment do
    abort "Demo data is for local use only." unless Rails.env.local?

    Demo::Loader.new.reset!
    puts "Loaded #{Event.count} events for #{CustomerAccount.count} customers."
  end
end

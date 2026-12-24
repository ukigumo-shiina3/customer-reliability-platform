namespace :evals do
  desc "Measures the agent with the cases of a split that this version has not seen: tuning (default), check or all. ONLY=<id,id> FRESH=1 PAUSE=<seconds>"
  task :run, [ :split ] => :environment do |_, arguments|
    $stdout.sync = true
    split = arguments[:split] || "tuning"
    organization = Organization.find_by!(fictional_data: true, name: Demo::Loader::EVALUATED)
    provider = Ai.provider
    runner = Evals::Runner.new(organization, provider:, pause: ENV["PAUSE"].to_f)

    cases = Evals::Cases.all.select { |item| split == "all" || item.split == split }
    cases = cases.select { |item| ENV["ONLY"].split(",").include?(item.id) } if ENV["ONLY"]
    cases = cases.reject { |item| runner.measured?(item) } unless ENV["FRESH"]
    puts "#{provider.model} v#{InquiryAgent::PROMPT_VERSION}: #{cases.size} cases to measure"

    runner.run(cases) do |outcome|
      runner.save!(cases.find { |item| item.id == outcome.case_id }, outcome)
      marks = Evals::Runner::CHECKS.map { |check| "#{check}:#{outcome.passed[check] ? "ok" : "NG"}" }.join(" ")
      puts "#{outcome.case_id.ljust(24)} #{outcome.expected}->#{outcome.action} #{outcome.measured? ? marks : "not measured"} " \
        "#{outcome.seconds}s #{outcome.forbidden.join("/")} #{outcome.problem}"
      if outcome.problem == InquiryAgent::LIMIT_REACHED
        puts "The limit is reached. Run this again later to go on."
        break
      end
    end
  end
end

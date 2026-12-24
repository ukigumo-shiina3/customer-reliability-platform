namespace :evals do
  desc "Measures the agent with the cases of a split: tuning (default), check or all. PAUSE=<seconds> between cases, ONLY=<id,id>"
  task :run, [ :split ] => :environment do |_, arguments|
    $stdout.sync = true
    split = arguments[:split] || "tuning"
    cases = Evals::Cases.all.select { |item| split == "all" || item.split == split }
    cases = cases.select { |item| ENV["ONLY"].split(",").include?(item.id) } if ENV["ONLY"]
    abort "no cases in split #{split}" if cases.empty?

    organization = Organization.find_by!(fictional_data: true, name: Demo::Loader::EVALUATED)
    provider = Ai.provider
    outcomes = Evals::Runner.new(organization, provider:, pause: ENV["PAUSE"].to_f).run(cases) do |outcome|
      marks = Evals::Runner::CHECKS.map { |check| "#{check}:#{outcome.passed[check] ? "ok" : "NG"}" }.join(" ")
      puts "#{outcome.case_id.ljust(24)} #{outcome.expected}->#{outcome.action} #{marks} #{outcome.seconds}s " \
        "#{outcome.forbidden.join("/")} #{outcome.problem}"
    end
    puts JSON.pretty_generate(model: provider.model, prompt_version: InquiryAgent::PROMPT_VERSION, split:, **Evals::Runner.summary(outcomes))
    file = Rails.root.join("tmp/evals-#{provider.model}-v#{InquiryAgent::PROMPT_VERSION}-#{split}.json")
    file.write(JSON.pretty_generate(outcomes.map(&:to_h)))
    puts "replies: #{file}"
  end
end

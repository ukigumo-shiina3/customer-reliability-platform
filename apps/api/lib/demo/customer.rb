module Demo
  # A fictional customer of the fictional attendance service.
  #
  # activity: usage on a given day as a share of normal, from the number of days ago.
  # steps_done: how many onboarding steps were completed, one every three days.
  # story: extra events that make a demo scenario (see Stories).
  Customer = Data.define(
    :id, :name, :plan, :contract_age, :users, :activity, :steps_done, :story, :settings, :source
  ) do
    def initialize(
      id:, name:, users:, plan: "standard", contract_age: 400, activity: ->(_days_ago) { 1.0 },
      steps_done: Service::ONBOARDING_STEPS.size, story: nil, settings: {}, source: :shared
    )
      super
    end

    def features
      Service::PLAN_FEATURES.fetch(plan)
    end
  end
end

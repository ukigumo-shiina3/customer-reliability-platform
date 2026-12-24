# A wrong setting should stop the start, not the first person who asks.
Rails.application.config.after_initialize { Ai.provider }

# Checking a password is slow on purpose, to protect it if the database leaks. The passwords of
# the public demo are on its login page, and on a small free server a few logins at the same
# time would keep it from answering anything else.
Rails.application.config.after_initialize do
  BCrypt::Engine.cost = 6 if PublicDemo.on?
end

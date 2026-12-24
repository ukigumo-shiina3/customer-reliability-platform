# Be sure to restart your server when you modify this file.

# Configure parameters to be partially matched (e.g. passw matches password) and filtered from the log file.
# Use this to limit dissemination of sensitive information.
# See the ActiveSupport::ParameterFilter documentation for supported notations and behaviors.
Rails.application.config.filter_parameters += [
  :passw, :email, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :ssn, :cvv, :cvc
]

# Deliveries contain error messages and settings from customers' systems; GraphQL variables
# contain what people wrote. Hidden whole, so a new field cannot be forgotten.
Rails.application.config.filter_parameters += [ /\Aevents\z/, /\Acustomers\z/, /\Avariables\z/ ]

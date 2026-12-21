class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAIL_FROM", "VolunteerHub <no-reply@volunteerhub.local>") }
  layout "mailer"
end

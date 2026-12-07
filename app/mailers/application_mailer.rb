class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAIL_FROM", "Inkline <noreply@inkline.app>") }
  layout "mailer"
end

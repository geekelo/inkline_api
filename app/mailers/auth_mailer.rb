class AuthMailer < ApplicationMailer
  def password_reset(user, reset_url)
    @user = user
    @reset_url = reset_url
    mail(to: user.email, subject: "Reset your Inkline password")
  end
end

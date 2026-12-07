class PasswordResetDelivery
  def self.deliver!(user:, reset_url:)
    new(user:, reset_url:).deliver!
  end

  def initialize(user:, reset_url:)
    @user = user
    @reset_url = reset_url
  end

  def deliver!
    Rails.logger.info("[password_reset] user=#{@user.id} email=#{@user.email} url=#{@reset_url}")

    if ENV["RESEND_API_KEY"].present?
      deliver_via_resend!
    else
      AuthMailer.password_reset(@user, @reset_url).deliver_now
    end
  end

  private

  def deliver_via_resend!
    require "net/http"
    require "json"

    uri = URI("https://api.resend.com/emails")
    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{ENV.fetch('RESEND_API_KEY')}"
    request["Content-Type"] = "application/json"
    request.body = {
      from: ENV.fetch("MAIL_FROM", "Inkline <onboarding@resend.dev>"),
      to: [@user.email],
      subject: "Reset your Inkline password",
      html: html_body,
      text: text_body
    }.to_json

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    return if response.is_a?(Net::HTTPSuccess)

    raise "Resend delivery failed (#{response.code}): #{response.body}"
  end

  def html_body
    name = ERB::Util.html_escape(@user.name.presence || "there")
    url = ERB::Util.html_escape(@reset_url)
    <<~HTML
      <p>Hi #{name},</p>
      <p>We received a request to reset your Inkline password.</p>
      <p><a href="#{url}">Choose a new password</a></p>
      <p>This link expires in 2 hours. If you did not request a reset, you can ignore this email.</p>
    HTML
  end

  def text_body
    <<~TEXT
      Hi #{@user.name.presence || "there"},

      We received a request to reset your Inkline password.

      Open this link to choose a new password:
      #{@reset_url}

      This link expires in 2 hours. If you did not request a reset, you can ignore this email.
    TEXT
  end
end

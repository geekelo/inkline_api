class JwtService
  ALGORITHM = "HS256"

  def self.encode(user)
    payload = {
      sub: user.id,
      email: user.email,
      exp: 30.days.from_now.to_i
    }
    JWT.encode(payload, secret, ALGORITHM)
  end

  def self.decode(token)
    body, = JWT.decode(token, secret, true, algorithm: ALGORITHM)
    body.with_indifferent_access
  rescue JWT::DecodeError
    nil
  end

  def self.secret
    ENV.fetch("JWT_SECRET") { Rails.application.credentials.secret_key_base }
  end
end

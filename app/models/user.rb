class User < ApplicationRecord
  RESET_TOKEN_EXPIRY = 2.hours

  has_secure_password

  has_many :pages, dependent: :destroy
  has_one :habit_state, dependent: :destroy
  has_one :library_state, dependent: :destroy
  has_one :expense_state, dependent: :destroy
  has_one :prayer_state, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, if: -> { new_record? || !password.nil? }

  before_validation :normalize_email

  def as_api_json
    {
      id: id,
      email: email,
      name: name,
      avatarUrl: avatar_url
    }
  end

  def generate_password_reset_token!
    raw = SecureRandom.urlsafe_base64(32)
    update!(
      reset_password_digest: self.class.digest_reset_token(raw),
      reset_password_sent_at: Time.current
    )
    raw
  end

  def password_reset_token_valid?(raw)
    return false if reset_password_digest.blank? || reset_password_sent_at.blank?
    return false if reset_password_sent_at < RESET_TOKEN_EXPIRY.ago

    ActiveSupport::SecurityUtils.secure_compare(
      reset_password_digest,
      self.class.digest_reset_token(raw.to_s)
    )
  end

  def clear_password_reset!
    update!(reset_password_digest: nil, reset_password_sent_at: nil)
  end

  def self.find_by_valid_password_reset_token(raw)
    digest = digest_reset_token(raw.to_s)
    user = find_by(reset_password_digest: digest)
    return nil unless user&.password_reset_token_valid?(raw)

    user
  end

  def self.digest_reset_token(raw)
    Digest::SHA256.hexdigest(raw.to_s)
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end

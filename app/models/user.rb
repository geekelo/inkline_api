class User < ApplicationRecord
  has_secure_password

  has_many :pages, dependent: :destroy
  has_one :habit_state, dependent: :destroy
  has_one :library_state, dependent: :destroy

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

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end

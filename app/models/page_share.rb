class PageShare < ApplicationRecord
  belongs_to :page

  before_validation :normalize_email

  validates :email, presence: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP },
                    uniqueness: { scope: :page_id, case_sensitive: false }

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end

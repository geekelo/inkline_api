class User < ApplicationRecord
  has_many :pages, dependent: :destroy
  has_one :habit_state, dependent: :destroy

  validates :google_uid, :email, presence: true, uniqueness: true

  def as_api_json
    {
      id: id,
      email: email,
      name: name,
      avatarUrl: avatar_url
    }
  end
end

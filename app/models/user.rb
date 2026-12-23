class User < ApplicationRecord
  include Closeable
  include Guest
  include Onboarding
  include Verification

  has_secure_password
  has_secure_token :api_token
  has_many :sessions, dependent: :destroy
  has_many :mandalas, dependent: :destroy
  has_many :grids, through: :mandalas
  has_many :tiles, through: :grids

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true
  validates :email_address, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :password, length: { minimum: 12 }, allow_nil: true
  validates :terms_of_service, acceptance: true
end

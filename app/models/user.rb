class User < ApplicationRecord
  has_secure_password  # uses bcrypt for password hashing

  validates :email, presence: true, uniqueness: true
  validates :role, presence: true, inclusion: { in: %w[admin user seller] }

  # set default role
  before_validation :set_default_role, on: :create

  has_one :cart
  has_many :orders

  private

  def set_default_role
    self.role ||= "user"
  end
end

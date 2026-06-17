class Order < ApplicationRecord
  belongs_to :user
  has_one :payment


  enum status: {
    pending: 0,
    paid: 1,
    cancelled: 2,
    refunded: 3
  }
  has_many :order_items, dependent: :destroy
end

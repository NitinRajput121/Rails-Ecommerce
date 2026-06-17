class OrderSerializer
  include FastJsonapi::ObjectSerializer
  attributes :id, :user_id, :status, :total_amount

  attribute :formatted_created_at do |order|
    order.created_at.strftime("%B %d, %Y")
  end

  has_many :order_items, serializer: OrderItemSerializer
end

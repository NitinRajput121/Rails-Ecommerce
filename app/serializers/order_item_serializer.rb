class OrderItemSerializer
  include FastJsonapi::ObjectSerializer
  attributes :id, :order_id, :product_id, :quantity, :price, :created_at

  belongs_to :product, serializer: ProductSerializer
end

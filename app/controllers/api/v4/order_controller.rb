class Api::V4::OrderController < ApplicationController
  before_action :authorize_request, only: [ :create, :show, :buy_now ]
  # before_action :authorize_admin, only: [ :index ]

def create
  cart = current_user.cart

  return render json: { error: "Cart is empty" }, status: :unprocessable_entity if cart.cart_items.empty?

  ActiveRecord::Base.transaction do
    # Calculate total with single query
    total = cart.cart_items.joins(:product)
                          .sum("cart_items.quantity * products.price")

    order = Order.create!(
      user: current_user,
      total_amount: total,
      status: "pending"
    )
    current_time = Time.current
    # Use pluck to get only needed data (no object instantiation)
    cart_data = cart.cart_items
                    .joins(:product)
                    .pluck(:product_id, :quantity, "products.price")

    # Build hashes from arrays (faster than object iteration)
    order_items = cart_data.map do |product_id, quantity, price|
      {
        order_id: order.id,
        product_id: product_id,
        quantity: quantity,
        price: price,
        created_at: current_time,
        updated_at: current_time
      }
    end

    OrderItem.insert_all!(order_items)
    cart.cart_items.delete_all

    render json: OrderSerializer.new(order.reload).serializable_hash
  end
end


  def show
    all_orders = current_user.orders
    render json: all_orders, include: :order_items
  end

  def index
    page = params[:page] || 1
    per_page = params[:per_page] || 5
    orders = Order.includes(order_items: :product).order(created_at: :desc).page(page).per(per_page)
    render json: OrderSerializer.new(
    orders,
    include: [ "order_items.product" ],
    meta: {
      pagination: {
        current_page: orders.current_page,
        total_pages: orders.total_pages,
        total_count: orders.total_count,
        per_page: orders.limit_value
      }
    }
  ).serializable_hash
  end

def buy_now
  product = Product.find_by(id: params[:product_id])
  return render json: { error: "Product not found" }, status: :not_found unless product

  quantity = params[:quantity].to_i
  return render json: { error: "Invalid quantity" }, status: :unprocessable_entity if quantity <= 0

  return render json: { error: "Out of stock" }, status: :unprocessable_entity if quantity > product.stock
  return render json: { error: "User not found" }, status: :not_found unless current_user

  ActiveRecord::Base.transaction do
    product.lock!   # prevent race condition

    # Double-check stock after lock
    if quantity > product.stock
      raise ActiveRecord::Rollback, "Out of stock"
    end

    order = Order.create!(
      user: current_user,
      total_amount: quantity * product.price
    )

    OrderItem.create!(
      order: order,
      product: product,
      quantity: quantity,
      price: product.price
    )

    product.update!(stock: product.stock - quantity)

    render json: OrderSerializer.new(order, include: [:order_items, :products]).serializable_hash, status: :created
  end
end


  private

  def cart_total(cart)
    cart.cart_items.sum do |item|
      item.quantity*item.product.price
    end
  end
end

class Api::V3::CartController < ApplicationController
  before_action :set_cart

  def create
    product = Product.find_by(id: params[:product_id])
    return  render json: { error: "product not found" }, status: :not_found unless product

    item = @cart.cart_items.find_or_initialize_by(product_id: product.id)
    item.quantity ||= 0
    item.quantity += 1
    if item.quantity > product.stock
     return  render json: { error: "Not enough stock available" }, status: :unprocessable_entity

    end
    item.save!

    render json: @cart, include: :cart_items
  end

  def getCart
    render json: @cart, include: :cart_items
  end

  def destroy
    item = @cart.cart_items.find_by(product_id: params[:product_id])
    item&.destroy

    render json: @cart, include: :cart_items
  end


  private

  def set_cart
    puts current_user
    if current_user
      @cart = Cart.find_or_create_by(user_id: current_user.id)
    else
      @cart = Cart.find_or_create_by(guest_token: guest_token)
    end
  end

  def guest_token
    request.headers["Guest-Token"] || SecureRandom.uuid
  end
end

class AuthenticationController < ApplicationController
  skip_before_action :authorize_request, only: [ :login, :signup ]


  def signup
    user = User.find_by(email: params[:email])
    if user
      render json: { errors: "user already exist" }, status: :unprocessable_entity
      return
    end
    user = User.new(user_params)
    if user.save
      transfer_guest_cart_to_user(user)
      render json: { user: user.slice(:id, :name, :email, :role) }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end


  # POST /login
  def login
    user = User.find_by(email: params[:email])
    if user&.authenticate(params[:password])
      token = JsonWebToken.encode(user_id: user.id, role: user.role)
      render json: { token: token }, status: :ok
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  private

  def user_params
    params.permit(:name, :email, :password, :password_confirmation, :role)
  end

  def transfer_guest_cart_to_user(user)
    guest_cart = Cart.find_by(guest_token: request.headers["Guest-Token"])
    if guest_cart
      guest_cart.update(user_id: user.id, guest_token: nil)
    end
  end
end

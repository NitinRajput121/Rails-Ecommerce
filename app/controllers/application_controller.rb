class ApplicationController < ActionController::API
  before_action :authorize_request
  attr_reader :current_user

  private

  def authorize_request
    header = request.headers["Authorization"]
    header = header.split(" ").last if header
    decoded = JsonWebToken.decode(header)
    if decoded
      @current_user = User.find_by(id: decoded[:user_id])
    else
      @current_user = nil
    end
  end

  # Role-based authorization
  def authorize_admin
    render json: { error: "Forbidden" }, status: :forbidden unless @current_user&.role == "admin"
  end
end

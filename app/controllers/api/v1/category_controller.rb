class Api::V1::CategoryController < ApplicationController
  before_action :authorize_admin, only: [ :create ]

  def create
    category = Category.new(category_param)
    if category.save
      render json: { data: category }, status: :created
    else
      render json: { errors: category.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def index
    categories = Category.all
    if categories
      render json: { data: categories }, status: :ok
    end
  end

  def show
    category = Category.find_by(params[:id])
    if category
      render json: { data: category }, status: :ok
    end
  end



  private

  def category_param
    params.require(:category).permit(:name)
  end
end

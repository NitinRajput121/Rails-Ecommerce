class Api::V1::SubCategoryController < ApplicationController
  before_action :authorize_admin
  before_action :set_category

  def create
    sub_category = @category.sub_categories.build(sub_category_param)

      if @sub_category.save
        render json: sub_category, status: :created
      else
        render json: { errors: sub_category.errors.full_messages },
               status: :unprocessable_entity
      end
  end

  private

  def sub_category_param
    params.require(:sub_category).permit(:name)
  end

  def set_category
    @category = Category.find_by(params[:category_id])
    render json: { error: "Category not found" }, status: :not_found unless @category
  end
end

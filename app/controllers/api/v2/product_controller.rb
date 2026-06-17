class Api::V2::ProductController < ApplicationController
  before_action :authorize_admin, only: [ :update,  :create ]
  before_action :set_product, only: [ :update ]

  def index
    page = (params[:page] || 1).to_i
    per_page = (params[:per_page] || 10).to_i
    query = params[:query]

    search = Product.search(search_body(query, page, per_page))

      render json: {
        products: search.records,
        meta: {
          current_page: page,
          per_page: per_page,
          total_records: search.results.total,
          total_pages: (search.results.total.to_f / per_page).ceil
        }
      }
  end

  def find
    page = params[:page] || 1
    per_page = params[:per_page] || 5
    products = products.page(page).per(per_page)
    products = products.search(params[:search]) if params[:search].present?

    render json: ProductSerializer.new(products).serializable_hash
  end

  def create
    product = Product.new(product_param)
    if product.save
      render json:  ProductSerializer.new(product), status: :created
    else
      render json: { errors: product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @product.update(product_param)
      render json: @product, status: :ok
    else
      render json: { errors: @product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def product_param
    params.permit(
        :name,
        :description,
        :price,
        :stock,
        :category_id,
        :sub_category_id,
        :image
        )
  end

  def set_product
    @product = Product.find_by(id: params[:id])
    render json: { error: "Product not found" }, status: :not_found unless @product
  end

  def search_body(query, page, per_page)
    body = {
      query: {
        bool: {
          must: [],
          filter: []
        }
      },
      from: (page - 1) * per_page,
      size: per_page
    }

    # text search
    if query.present?
      body[:query][:bool][:must] << {
        multi_match: {
          query: query,
          fields: [ "name", "description" ]
        }
      }
    end

    # price filter
    if params[:min_price].present? || params[:max_price].present?
      body[:query][:bool][:filter] << {
        range: {
          price: {
            gte: params[:min_price],
            lte: params[:max_price]
          }.compact
        }
      }
    end

   body
  end
end

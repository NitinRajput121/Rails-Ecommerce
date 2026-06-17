class ProductSerializer
  include FastJsonapi::ObjectSerializer
  attributes :id, :name, :description, :price, :stock, :category_id, :sub_category_id
  attribute :image_url do |product|
    if product.image.attached?
      Rails.application.routes.url_helpers.url_for(product.image)
    end
  end
end

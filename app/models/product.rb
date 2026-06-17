class Product < ApplicationRecord
  belongs_to :category
  belongs_to :sub_category

  scope :search, ->(query) {
    where(
      "name ILIKE :q || description ILIKE :q",
      q: "%#{query}%"
    )
  }

  scope :in_stock, ->(q = 0) {
    where("quantity > ?", q)
  }
# or
#   scope :search, ->(query) {
#   where(
#     "name ILIKE ? OR description ILIKE ?",
#     "%#{query}%",
#     "%#{query}%"
#   )
# }

  before_commit :purge_old_image

  has_many :cart_items, dependent: :destroy
  has_many :carts, through: :cart_items
  has_one_attached :image
  validates :image, presence: true, content_type: %w[ image/png image/jpg image/jpeg],
  size: { less_than: 5.megabytes }


  include Elasticsearch::Model
  include Elasticsearch::Model::Callbacks

  index_name "products"

  settings do
    mappings dynamic: false do
      indexes :name, type: :text
      indexes :description, type: :text
      indexes :price, type: :float
    end
  end

  private

  def purge_old_image
    image.purge_later if image.attached? && image.changed?
  end
end

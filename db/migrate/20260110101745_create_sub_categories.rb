class CreateSubCategories < ActiveRecord::Migration[7.2]
  def change
    create_table :sub_categories do |t|
      t.string :name
      t.references :category, null: false
      t.timestamps
    end
  end
end

class ChangeStatusTypeInOrders < ActiveRecord::Migration[7.2]
  def change
    # 1. drop the string default
    change_column_default :orders, :status, nil
    # 2. convert and switch to integer with new default
    change_column :orders, :status, :integer, using: '0', default: 0
  end
end

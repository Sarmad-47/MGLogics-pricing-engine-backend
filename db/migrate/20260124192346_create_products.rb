class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string  :name, null: false
      t.string  :category, null: false
      t.integer :stock_quantity, null: false, default: 0

      # 10 digits before and 2 digits after
      # 9999999999.99 (example)
      t.decimal :base_price, precision: 12, scale: 2, null: false, default: 0
      t.decimal :proposed_price, precision: 12, scale: 2, default: 0

      t.timestamps
    end
  end
end

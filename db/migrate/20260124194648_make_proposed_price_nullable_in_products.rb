class MakeProposedPriceNullableInProducts < ActiveRecord::Migration[7.0]
  def change
    change_column_default :products, :proposed_price, from: 0, to: nil
    change_column_null :products, :proposed_price, true
  end
end

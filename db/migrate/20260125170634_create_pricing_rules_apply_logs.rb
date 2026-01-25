class CreatePricingRulesApplyLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :pricing_rules_apply_logs do |t|
      t.datetime :applied_at, null: false
      t.integer :affected_products_count, null: false, default: 0
      t.timestamps
    end
  end
end

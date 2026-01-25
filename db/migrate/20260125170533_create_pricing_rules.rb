class CreatePricingRules < ActiveRecord::Migration[8.1]
  def change
    create_table :pricing_rules do |t|
      t.boolean :enabled, null: false, default: true
      t.integer :priority, null: false

      # These mirror the frontend objects:
      # condition: { field, operator, value }
      # action:    { type, value }
      t.jsonb :condition, null: false, default: {}
      t.jsonb :action, null: false, default: {}

      t.timestamps
    end

    add_index :pricing_rules, :enabled
    add_index :pricing_rules, :priority
  end
end

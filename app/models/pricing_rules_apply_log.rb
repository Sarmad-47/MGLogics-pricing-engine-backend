class PricingRulesApplyLog < ApplicationRecord
  validates :applied_at, presence: true
  validates :affected_products_count, presence: true,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end

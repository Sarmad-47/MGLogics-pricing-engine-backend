class PricingRule < ApplicationRecord
  # Active rules only (enabled) ordered by priority (1 is highest priority)
  scope :active, -> { where(enabled: true).order(priority: :asc, created_at: :asc) }

  CONDITION_FIELDS = %w[category stock_quantity base_price].freeze
  CONDITION_OPERATORS = %w[eq lt gt].freeze
  ACTION_TYPES = %w[increase_pct decrease_pct increase_fixed decrease_fixed].freeze

  # Invalid Priority Edge case handled
  validates :priority, presence: true, numericality: { only_integer: true, greater_than: 0 }

  validate :validate_condition_shape
  validate :validate_action_shape

  # Convenience readers to keep service code clean
  def condition_field = condition["field"]
  def condition_operator = condition["operator"]
  def condition_value = condition["value"]

  def action_type = action["type"]
  def action_value = action["value"]

  private

  # Ensures condition matches: { field, operator, value }
  def validate_condition_shape
    errors.add(:condition, "must include field") unless CONDITION_FIELDS.include?(condition_field)
    errors.add(:condition, "must include operator") unless CONDITION_OPERATORS.include?(condition_operator)

    # Value must exist (string for category, numeric for others)
    if condition_field == "category"
      errors.add(:condition, "value can't be blank") if condition_value.to_s.strip.empty?
    else
      errors.add(:condition, "value must be numeric") unless numeric?(condition_value)
    end
  end

  # Ensures action matches: { type, value }
  def validate_action_shape
    errors.add(:action, "must include type") unless ACTION_TYPES.include?(action_type)
    errors.add(:action, "value must be numeric") unless numeric?(action_value)
  end

  def numeric?(v)
    !!Float(v) rescue false
  end
end

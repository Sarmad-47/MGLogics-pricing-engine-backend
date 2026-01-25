class PriceCalculatorService
  # Public: Calculates the proposed price for a product.
  #
  # Rules:
  # - A product may match multiple rules
  # - Only ONE rule may be applied
  # - Highest priority wins (priority 1 is highest)
  # - If no rule matches, base_price is returned unchanged
  #
  # Returns:
  # { price: BigDecimal, applied_rule: PricingRule | nil }
  def initialize(product:, rules:)
    @product = product
    @rules = Array(rules)
  end

  def call
    base = to_decimal(@product.base_price)

    # if priorities tie, the older rule wins. (Edge case handled)
    winning_rule = @rules
      .select { |rule| matches?(rule) }
      .min_by { |rule| [rule.priority, rule.created_at] } # tie-breaker

    return { price: base, applied_rule: nil } unless winning_rule

    { price: apply_action(base, winning_rule), applied_rule: winning_rule }
  end

  private

  def matches?(rule)
    field = rule.condition_field
    op = rule.condition_operator
    val = rule.condition_value

    left =
      case field
      when "category" then @product.category.to_s.downcase
      when "stock_quantity" then @product.stock_quantity.to_i
      when "base_price" then to_decimal(@product.base_price)
      else nil
      end

    right =
      if field == "category"
        val.to_s.downcase
      else
        to_decimal(val)
      end

    case op
    when "eq" then left == right
    when "lt" then left < right
    when "gt" then left > right
    else false
    end
  end

  def apply_action(base, rule)
    type = rule.action_type
    value = to_decimal(rule.action_value)

    new_price =
      case type
      when "increase_pct" then base * (1 + value / 100)
      when "decrease_pct" then base * (1 - value / 100)
      when "increase_fixed" then base + value
      when "decrease_fixed" then base - value
      else base
      end

    # Clamp to 0 and round to 2 decimals for DB/UI consistency
    # fractional cents become valid cents. (Edge case handled)
    [new_price, 0.to_d].max.round(2)
  end

  def to_decimal(v)
    BigDecimal(v.to_s)
  end
end

# Sidekiq job :Apply rules to all products (Atomic)

class ApplyPricingRulesWorker
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 3

  # Atomic state guarantee:
  # - We wrap the entire update + log insert in ONE DB transaction.
  # - If any error occurs midway, Rails rolls back everything.
  def perform
    # even if a rule is deleted mid-run, 
    # the job continues with that snapshot consistently (no crash / no partial inconsistency inside the job).
    # Edge case handled
    rules = PricingRule.active.to_a
    affected = 0

    Product.transaction do
      Product.find_each(batch_size: 500) do |product|
        result = PriceCalculatorService.new(product: product, rules: rules).call
        new_price = result[:price]

        # If the proposed_price already equals calculated price, skip
        current_proposed = product.proposed_price.nil? ? nil : BigDecimal(product.proposed_price.to_s).round(2)
        next if current_proposed == new_price

        # Update proposed_price only; base_price remains untouched forever
        product.update!(proposed_price: new_price)
        affected += 1
      end

      # Log entry only created if transaction commits successfully
      PricingRulesApplyLog.create!(
        applied_at: Time.current,
        affected_products_count: affected
      )
    end
  end
end

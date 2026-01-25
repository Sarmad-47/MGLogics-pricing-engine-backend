class PricingRulesController < ApplicationController
  # GET /pricing_rules
  def index
    render json: PricingRule.order(priority: :asc, created_at: :asc), status: :ok
  end

  # POST /pricing_rules
  def create
    rule = PricingRule.new(pricing_rule_params)

    if rule.save
      render json: rule, status: :created
    else
      render json: { errors: rule.errors }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /pricing_rules/:id
  def update
    rule = PricingRule.find(params[:id])

    if rule.update(pricing_rule_params)
      render json: rule, status: :ok
    else
      render json: { errors: rule.errors }, status: :unprocessable_entity
    end
  end

  # DELETE /pricing_rules/:id
  def destroy
    rule = PricingRule.find(params[:id])
    rule.destroy
    render json: { message: "Rule deleted" }, status: :ok
  end

  # POST /pricing_rules/apply
  # Enqueues Sidekiq job and returns immediately
  def apply
    jid = ApplyPricingRulesWorker.perform_async
    render json: { message: "Apply rules job started", job_id: jid }, status: :accepted
  end

  private

  # This permits the SAME nested structure my frontend uses:
  # condition: { field, operator, value }
  # action:    { type, value }
  def pricing_rule_params
    params.require(:pricing_rule).permit(
      :enabled,
      :priority,
      condition: [:field, :operator, :value],
      action: [:type, :value]
    )
  end
end

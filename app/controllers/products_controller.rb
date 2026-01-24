class ProductsController < ApplicationController
  before_action :set_product, only: [:show, :update, :destroy]

  # GET /products
  def index
    products = Product.order(created_at: :desc)
    render json: products, status: :ok
  end

  # GET /products/:id
  def show
    render json: @product, status: :ok
  end

  # POST /products
  def create
    result = Products::Create.new(product_params).call

    if result.success?
      render json: result.data, status: :created
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /products/:id
  def update
    result = Products::Update.new(@product, product_params).call

    if result.success?
      render json: result.data, status: :ok
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  # DELETE /products/:id
  def destroy
    result = Products::Destroy.new(@product).call

    if result.success?
      render json: { message: "Product deleted successfully" }, status: :ok
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(
      :name,
      :category,
      :stock_quantity,
      :base_price,
      :proposed_price
    )
  end
end

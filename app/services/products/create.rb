module Products
  class Create
    def initialize(params)
      @params = params
    end

    def call
      product = Product.new(@params)

      if product.save
        ServiceResult.success(product)
      else
        ServiceResult.failure(product.errors)
      end
    end
  end
end

module Products
  class Update
    def initialize(product, params)
      @product = product
      @params = params
    end

    def call
      if @product.update(@params)
        ServiceResult.success(@product)
      else
        ServiceResult.failure(@product.errors)
      end
    end
  end
end

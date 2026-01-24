module Products
  class Destroy
    def initialize(product)
      @product = product
    end

    def call
      if @product.destroy
        ServiceResult.success(@product)
      else
        ServiceResult.failure(@product.errors)
      end
    end
  end
end

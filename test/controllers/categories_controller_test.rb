require "test_helper"

class CategoriesControllerTest < ActionDispatch::IntegrationTest
  setup do
    login
    @category = categories(:clothes)
  end

  test "should get index" do
    get categories_url
    assert_response :success
  end

  test "should get new" do
    get new_category_url
    assert_response :success
  end

  test "should create category" do
    assert_difference("Category.count") do
      post categories_url, params: { category: { name: @category.name } }
    end

    assert_redirected_to categories_url
  end


  test "should get edit" do
    get edit_category_url(@category)
    assert_response :success
  end

  test "should update category" do
    patch category_url(@category), params: { category: { name: @category.name } }
    assert_redirected_to categories_url
  end

  test "should destroy category" do
    assert_difference("Category.count", -1) do
      delete category_url(@category)
    end

    assert_redirected_to categories_url
  end

  test "does not allow a non-admin to view categories index" do
    login(users(:maria))
    get categories_url
    assert_redirected_to products_path
  end

  test "does not allow a non-admin to view the new category form" do
    login(users(:maria))
    get new_category_url
    assert_redirected_to products_path
  end

  test "does not allow a non-admin to create a category" do
    login(users(:maria))
    assert_no_difference("Category.count") do
      post categories_url, params: { category: { name: "Nueva categoria" } }
    end
    assert_redirected_to products_path
  end

  test "does not allow a non-admin to view the edit category form" do
    login(users(:maria))
    get edit_category_url(@category)
    assert_redirected_to products_path
  end

  test "does not allow a non-admin to update a category" do
    login(users(:maria))
    patch category_url(@category), params: { category: { name: "Hackeado" } }
    assert_redirected_to products_path
    assert_not_equal "Hackeado", @category.reload.name
  end

  test "does not allow a non-admin to destroy a category" do
    login(users(:maria))
    assert_no_difference("Category.count") do
      delete category_url(@category)
    end
    assert_redirected_to products_path
  end

  test "does not allow deleting a category that has products, and shows a friendly alert" do
    category = categories(:videogames)
    assert_no_difference("Category.count") do
      delete category_url(category)
    end
    assert_redirected_to categories_path
    assert_equal I18n.t("categories.destroy.has_products"), flash[:alert]
  end

  test "the index shows the exact product count for a category with many products" do
    videogames = categories(:videogames)
    get categories_url
    assert_select "#category_#{videogames.id} p.text-xs", text: "#{videogames.products.count} productos", count: 1
  end

  test "the index shows 0 productos for a category with no products" do
    clothes = categories(:clothes)
    get categories_url
    assert_select "#category_#{clothes.id} p.text-xs", text: "0 productos", count: 1
  end

  test "the index uses the singular form when a category has exactly one product" do
    category = Category.create!(name: "ZZ Unitaria")
    Product.create!(title: "Camiseta", description: "desc", price: 10, category: category, user: users(:paco))
    get categories_url
    assert_select "#category_#{category.id} p.text-xs", text: "1 producto", count: 1
  end

  test "shows an empty state message when there are no categories" do
    Message.delete_all
    Conversation.delete_all
    Favorite.delete_all
    ProductRequest.delete_all
    Product.delete_all
    Category.delete_all

    get categories_url
    assert_includes response.body, I18n.t("categories.index.empty")
  end
end

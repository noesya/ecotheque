require "test_helper"

class MaterialsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @material = materials(:one)
  end

  test "should get index" do
    get materials_url
    assert_response :success
  end

  test "should show material" do
    get material_url(@material)
    assert_response :success
  end

  test "should get glossary" do
    get options_materials_url
    assert_response :success
  end

  test "should get option" do
    option = structure_options(:two)
    get option_materials_url(item_slug: option.item.slug, option_slug: option.slug)
    assert_response :success
    assert_includes response.body, @material.name
  end
end

require "test_helper"

class TechnicsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @technic = technics(:one)
  end

  test "should get index" do
    get technics_url
    assert_response :success
  end

  test "should show technic" do
    get technic_url(@technic)
    assert_response :success
  end

  test "should get glossary" do
    get options_technics_url
    assert_response :success
  end
end

require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "should show page" do
    get "/#{pages(:toolbox_child).path}"
    assert_response :success
  end
end

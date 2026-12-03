require "test_helper"

class ProjectsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @project = projects(:one)
  end

  test "should get index" do
    get projects_url
    assert_response :success
  end

  test "should show project" do
    get project_url(@project)
    assert_response :success
  end

  test "should get glossary" do
    get options_projects_url
    assert_response :success
  end
end

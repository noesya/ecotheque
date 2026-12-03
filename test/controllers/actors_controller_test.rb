require "test_helper"

class ActorsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @actor = actors(:one)
  end

  test "should get index" do
    get actors_url
    assert_response :success
  end

  test "should get index in a region" do
    get actors_url(region_slug: regions(:one).slug)
    assert_response :success
  end

  test "should get map" do
    get map_actors_url
    assert_response :success
  end

  test "should show actor" do
    get actor_url(@actor)
    assert_response :success
  end

  test "should get glossary" do
    get options_actors_url
    assert_response :success
  end

  test "should get option" do
    option = structure_options(:one)
    get option_actors_url(item_slug: option.item.slug, option_slug: option.slug)
    assert_response :success
    assert_includes response.body, @actor.name
  end

  test "should filter with facets" do
    get actors_url, params: { facets: { familles: structure_options(:one).slug } }
    assert_response :success
    assert_includes response.body, @actor.name
    assert_not_includes response.body, actors(:two).name
  end

  test "should accept the maximum number of facet values" do
    values = Array.new(FacetedSearch::Facets.max_selected_values) { |i| "option-#{i}" }.join(',')
    get actors_url, params: { facets: { familles: values } }
    assert_response :success
  end

  test "should refuse too many facet values" do
    values = Array.new(FacetedSearch::Facets.max_selected_values + 1) { |i| "option-#{i}" }.join(',')
    get actors_url, params: { facets: { familles: values } }
    assert_response :bad_request
  end

  test "should not count the search by name in facet values" do
    get actors_url, params: { facets: { name: 'a,' * 20 } }
    assert_response :success
  end
end

require "test_helper"

class LogEntriesControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get log_entries_new_url
    assert_response :success
  end

  test "should get create" do
    get log_entries_create_url
    assert_response :success
  end

  test "should get index" do
    get log_entries_index_url
    assert_response :success
  end
end

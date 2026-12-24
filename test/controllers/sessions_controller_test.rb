require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  test "new" do
    get new_session_path
    assert_response :success
  end

  test "create with valid credentials" do
    post session_path, params: { email_address: @user.email_address, password: "password" }

    assert_redirected_to root_path
    assert cookies[:session_id]
  end

  test "signing in opens the page that asked for it" do
    get mandala_path(mandalas(:one))
    sign_in

    assert_redirected_to mandala_path(mandalas(:one))
  end

  test "a HEAD request is remembered like the GET it stands for" do
    head mandala_path(mandalas(:one))
    sign_in

    assert_redirected_to mandala_path(mandalas(:one))
  end

  test "signing in after a click on a ring goes back to the page the ring is on" do
    post mandala_tile_drill_path(mandalas(:one), tiles(:one)), headers: { "Referer" => mandala_url(mandalas(:one)) }
    assert_redirected_to new_session_path
    sign_in

    assert_redirected_to mandala_path(mandalas(:one))
    follow_redirect!
    assert_response :success
  end

  test "signing in after signing out of an ended session goes home" do
    delete session_path
    sign_in

    assert_redirected_to root_path
  end

  test "signing in never leads to another site" do
    post mandala_tile_drill_path(mandalas(:one), tiles(:one)), headers: { "Referer" => "https://evil.example/" }
    sign_in

    assert_redirected_to root_path
  end

  test "create with invalid credentials" do
    post session_path, params: { email_address: @user.email_address, password: "wrong" }

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
  end

  test "destroy" do
    sign_in_as(users(:one))

    delete session_path

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
  end

  private
    def sign_in
      post session_path, params: { email_address: @user.email_address, password: "password" }
    end
end

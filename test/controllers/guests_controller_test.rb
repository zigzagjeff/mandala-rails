require "test_helper"

class GuestsControllerTest < ActionDispatch::IntegrationTest
  test "create lands a visitor in their own filled-in mandala" do
    assert_difference -> { User.where(guest: true).count }, 1 do
      post guest_path
    end

    guest = User.find_by!(guest: true)
    assert_redirected_to mandala_path(guest.mandalas.sole)
    follow_redirect!
    assert_response :success
    assert_select ".app-banner", /deleted on #{guest.deletes_on.to_date.to_fs(:long)}/
    assert_select ".app-banner", count: 1
    assert_select ".mandala-hint"
    assert_not_in_body guest.email_address
  end

  test "create makes no second user for someone already signed in" do
    sign_in_as users(:one)

    assert_no_difference "User.count" do
      post guest_path
    end

    assert_redirected_to root_path
  end

  test "create rate limits repeated attempts" do
    11.times do
      post guest_path
      cookies.delete "session_id"
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_select "div", /Try again later/
  end

  test "a guest can write and drill" do
    post guest_path
    mandala = User.find_by!(guest: true).mandalas.sole
    tile = mandala.root_grid.tiles.find_by!(position: 8)

    patch mandala_tile_path(mandala, tile), params: { tile: { title: "Plant a garden" } }
    assert_equal "Plant a garden", tile.reload.title

    post mandala_tile_drill_path(mandala, tile)
    assert_redirected_to mandala_grid_path(mandala, tile.reload.child_grid)
  end

  test "signing up keeps the guest's mandala" do
    post guest_path
    guest = User.find_by!(guest: true)

    assert_no_difference "User.count" do
      assert_enqueued_with job: Verifications::VerifyJob do
        post registrations_path, params: { email_address: "kept@example.com", password: "a-secure-passphrase", password_confirmation: "a-secure-passphrase", terms_of_service: "1" }
      end
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_select ".mandala-title", "On my mind"
    assert_not guest.reload.guest?
  end

  test "a sign-up that fails leaves the guest where they were" do
    post guest_path

    post registrations_path, params: { email_address: "kept@example.com", password: "short", password_confirmation: "short", terms_of_service: "1" }

    assert_response :unprocessable_entity
    assert_select ".app-nav-user", "Guest"
    assert User.exists?(guest: true)
  end

  test "account pages send a guest to sign up" do
    post guest_path
    guest = User.find_by!(guest: true)

    get account_path
    assert_redirected_to new_registration_path

    delete account_closure_path
    assert_redirected_to new_registration_path
    assert guest.reload.closed?

    assert_no_enqueued_jobs only: Verifications::VerifyJob do
      post email_verifications_path
    end
    assert_redirected_to new_registration_path
  end

  test "a guest's cookie does not open the API" do
    post guest_path

    get api_v1_mandalas_path, headers: { "Authorization" => "Bearer wrong" }

    assert_response :unauthorized
  end
end

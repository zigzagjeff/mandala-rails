require "application_system_test_case"

class GuestTest < ApplicationSystemTestCase
  test "a visitor clicks the sample mandala and is inside their own" do
    visit root_path
    find("button.home-mandala").click

    assert_text "You're here as a guest"
    find("button[aria-label='Open sub-grid for Mandala']").send_keys :enter
    assert_text "The problem"
  end
end

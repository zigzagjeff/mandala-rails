require "application_system_test_case"

class GuestTest < ApplicationSystemTestCase
  test "a visitor clicks the sample mandala and is inside their own" do
    visit root_path
    find("button.home-mandala").click

    assert_text "You're here as a guest"
    click_on "Open sub-grid for Mandala"
    assert_text "The problem"
  end
end

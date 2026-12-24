require "application_system_test_case"

class GuestTest < ApplicationSystemTestCase
  test "a visitor clicks the sample mandala and is inside their own" do
    visit root_path
    find("button.home-mandala").click

    assert_text "You're here as a guest"
    find("button[aria-label='Open sub-grid for Mandala']").send_keys :enter
    assert_text "The problem"
  end

  test "a visitor clicks a project's name and can follow its link" do
    visit root_path
    find("button.home-mandala").click
    click_link "Salos Press"

    assert_link "Visit Salos Press", href: "https://salospress.com"
    click_on "Edit"
    assert_selector "lexxy-editor", text: "Visit Salos Press"
  end
end

require "application_system_test_case"

class MandalasTest < ApplicationSystemTestCase
  setup do
    @mandala = mandalas(:one)
    sign_in_as users(:one)
  end

  test "dismissing the delete dialog keeps the mandala" do
    dismiss_confirm(/Delete “#{@mandala.title}”/) { click_on "Delete" }

    assert_text @mandala.title
    assert Mandala.exists?(@mandala.id)
  end

  test "accepting the delete dialog deletes the mandala" do
    accept_confirm(/Delete “#{@mandala.title}”/) { click_on "Delete" }

    assert_text "Mandala deleted."
    assert_not Mandala.exists?(@mandala.id)
  end
end

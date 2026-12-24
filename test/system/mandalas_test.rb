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

  test "a long word stays inside the ring on a phone" do
    tiles(:one).update!(title: "Internationalization")
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride",
      width: 375, height: 812, deviceScaleFactor: 1, mobile: true)
    visit mandala_path(mandalas(:one))

    title = find(".tile-title", text: "Internationalization")
    assert_operator title.evaluate_script("this.offsetWidth"), :<=, title.evaluate_script("this.parentElement.clientWidth")
    assert_operator title.evaluate_script("this.scrollWidth"), :<=, title.evaluate_script("this.clientWidth")
  ensure
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end
end

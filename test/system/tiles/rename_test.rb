require "application_system_test_case"

class Tiles::RenameTest < ApplicationSystemTestCase
  include ActiveJob::TestHelper

  setup do
    @tile = tiles(:one)
    sign_in_as users(:one)
    visit mandala_path(mandalas(:one))
  end

  test "Enter saves the new title" do
    rename_to "By Enter"
    title_field.send_keys :enter

    assert_link "Rename By Enter"
    assert_equal "By Enter", @tile.reload.title
  end

  test "clicking away saves the new title" do
    rename_to "By clicking away"
    click_away

    assert_link "Rename By clicking away"
    assert_equal "By clicking away", @tile.reload.title
  end

  test "clicking a link elsewhere on the page saves the new title" do
    rename_to "On my way out"
    click_on "← My Mandalas"

    assert_text "New Mandala"
    click_on "Open"
    assert_link "Rename On my way out"
  end

  # A tap in phone Safari can leave the focus where it was, as a scripted click does.
  test "a tap elsewhere that takes no focus saves the new title" do
    rename_to "By tapping away"
    execute_script "arguments[0].click()", find(".mandala-show-header")

    assert_link "Rename By tapping away"
    assert_equal "By tapping away", @tile.reload.title
  end

  test "Escape puts the old title back" do
    rename_to "Never mind"
    title_field.send_keys :escape

    assert_title_kept
  end

  test "the cancel link puts the old title back" do
    rename_to "Never mind"
    find(".tile-rename-cancel").click

    assert_title_kept
  end

  test "clicking away without typing records no change" do
    assert_no_difference -> { @tile.events.count } do
      click_on "Rename #{@tile.title}"
      assert_field "tile[title]"
      click_away
      assert_title_kept
    end
  end

  # The refresh an agent's write broadcasts redraws every tile on the page.
  test "a change made elsewhere leaves a rename in progress alone" do
    wait_for_cable_connection
    rename_to "Still typing"

    change_elsewhere = grids(:one).tiles.create!(position: 2, title: "Before")
    perform_enqueued_jobs do
      Current.set(user: users(:one)) { change_elsewhere.update!(title: "Written by an agent") }
    end

    assert_link "Rename Written by an agent"
    assert_field "tile[title]", with: "Still typing"
    assert_no_link "Rename BFP Community"
    assert_equal "BFP Community", @tile.reload.title

    title_field.send_keys :enter
    assert_link "Rename Still typing"
  end

  private
    def click_away
      find(".mandala-show-header").click
    end

    def rename_to(title)
      click_on "Rename #{@tile.title}"
      fill_in "tile[title]", with: title
    end

    def title_field
      find_field("tile[title]")
    end

    def assert_title_kept
      assert_no_field "tile[title]"
      assert_link "Rename #{@tile.title}"
      assert_equal @tile.title, @tile.reload.title
    end
end

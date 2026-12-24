require "application_system_test_case"

class Tiles::DraftTest < ApplicationSystemTestCase
  NOTICE = "Not saved yet"

  setup do
    @mandala, @tile = mandalas(:one), tiles(:one)
    @tile.update!(body: "<p>Already saved.</p>")
    sign_in_as users(:one)
    visit mandala_path(@mandala)
    open_tile
  end

  test "writing survives the Back link" do
    write "Half a thought."
    click_on "← Back"

    assert_writing_kept
  end

  test "writing survives the brand link" do
    write "Half a thought."
    click_on "Mandala", exact: true
    assert_text "New Mandala"
    visit mandala_path(@mandala)

    assert_writing_kept
  end

  test "writing survives the browser's back button" do
    write "Half a thought."
    go_back
    click_on "Continue writing"

    assert_text "Half a thought."
    assert_text NOTICE
  end

  test "writing survives closing the tab" do
    tab = open_new_window
    within_window tab do
      visit edit_mandala_tile_path(@mandala, @tile)
      write "Half a thought."
      tab.close
    end
    visit mandala_path(@mandala)

    assert_writing_kept
  end

  test "writing survives a reload, and saves as restored" do
    write "Half a thought."
    refresh

    assert_text "Half a thought."
    click_on "Save"
    assert_link @tile.title
    assert_equal "Already saved. Half a thought.", @tile.reload.body.to_plain_text
  end

  test "an unsaved title does not bring an old body back with it" do
    fill_in "tile[title]", with: "Half a title"
    @tile.update!(body: "<p>Changed elsewhere.</p>")
    refresh

    assert_field "tile[title]", with: "Half a title"
    assert_text "Changed elsewhere."
    assert_no_text "Already saved."
  end

  test "writing survives a save the server refuses" do
    execute_script "document.querySelector('[name=\"tile[title]\"]').removeAttribute('maxlength')"
    write "Half a thought."
    fill_in "tile[title]", with: "x" * (Tile::TITLE_MAX_LENGTH + 1)
    click_on "Save"
    assert_text "61/60"
    assert_text NOTICE
    visit mandala_path(@mandala)

    assert_writing_kept
  end

  test "a title typed and left comes back too" do
    fill_in "tile[title]", with: "Half a title"
    click_on "← Back"
    open_tile

    assert_field "tile[title]", with: "Half a title"
    assert_text "12/60"
  end

  test "the reading page says when this browser holds unsaved writing" do
    write "Half a thought."
    click_on "← Back"
    read_tile
    assert_no_text "Half a thought."
    click_on "Continue writing"
    assert_text "Half a thought."

    click_on "Cancel"
    read_tile
    assert_no_text "Continue writing"
  end

  test "Cancel throws the writing away" do
    write "Half a thought."
    click_on "Cancel"
    open_tile

    assert_only_saved_writing
  end

  test "saving leaves no draft behind" do
    write "A whole thought."
    click_on "Save"
    open_tile

    assert_text "A whole thought."
    assert_no_text NOTICE

    @tile.update!(body: "<p>Changed elsewhere.</p>")
    visit edit_mandala_tile_path(@mandala, @tile)
    assert_text "Changed elsewhere."
    assert_no_text "A whole thought."
  end

  test "opening and leaving without typing keeps no draft" do
    click_on "← Back"
    open_tile

    assert_only_saved_writing
  end

  test "writing survives a save after the session ended" do
    write "Half a thought."
    users(:one).sessions.destroy_all
    click_on "Save"
    fill_in "email_address", with: users(:one).email_address
    fill_in "password", with: "password"
    click_on "Sign in"
    assert_button "Sign out"
    assert_current_path edit_mandala_tile_path(@mandala, @tile)
    assert_text "Half a thought."
    assert_text NOTICE
  end

  private
    def open_tile
      read_tile
      click_on "Edit"
      assert_selector "lexxy-editor [contenteditable]"
    end

    def read_tile
      assert_link @tile.title
      assert_no_selector "html[aria-busy]"
      click_link @tile.title
      assert_text "Already saved."
      assert_no_selector "html[aria-busy]"
    end

    def write(text)
      find("lexxy-editor [contenteditable]").send_keys " #{text}"
      assert_text text
    end

    def assert_writing_kept
      open_tile
      assert_text "Half a thought."
      assert_text NOTICE
      assert_equal "Already saved.", @tile.reload.body.to_plain_text
    end

    def assert_only_saved_writing
      assert_text "Already saved."
      assert_no_text "Half a thought."
      assert_no_text NOTICE
    end
end

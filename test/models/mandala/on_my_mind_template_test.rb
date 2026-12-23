require "test_helper"

class Mandala::OnMyMindTemplateTest < ActiveSupport::TestCase
  setup { @mandala = Mandala::OnMyMindTemplate.seed_for(users(:one)) }

  test "fills every square, so the first screen has no blanks" do
    assert_equal Mandala::OnMyMindTemplate.tile_titles, @mandala.root_grid.tiles.positioned.map(&:title)
    assert @mandala.root_grid.tiles.all? { |tile| tile.title.present? }
    assert_equal "On my mind", @mandala.center_tile.title
  end

  test "fills the grid inside the Mandala square" do
    sub_grid = @mandala.root_grid.tiles.find_by!(title: "Mandala").child_grid

    assert_equal "Mandala", sub_grid.center_tile.title
    assert sub_grid.tiles.all? { |tile| tile.title.present? }
  end

  test "records no events while seeding, even with a Current user" do
    Current.user = users(:one)

    assert_empty Mandala::OnMyMindTemplate.seed_for(users(:one)).events
  end
end

# A mandala that arrives filled in. Subclasses hold the content: a TITLE and
# the SURROUNDING_TILES by position. A tile's own :tiles fill its sub-grid.
#
# Mandala#seed_root_grid and Tile#drill title the center tiles.
class Mandala::Template
  def self.seed_for(user)
    new(user).seed
  end

  def initialize(user)
    @user = user
  end

  # Seeding is silent by design, not by circumstance: suppression wraps the
  # mandala's own creation too, so no event records even when a Current.user is
  # set (a console or admin path), where otherwise the seed would attribute a
  # mandala_created event to whoever happened to be acting.
  def seed
    Event.suppressing_recording do
      @user.mandalas.create!(title: self.class::TITLE).tap do |mandala|
        fill_surrounding_tiles mandala.root_grid, self.class::SURROUNDING_TILES
      end
    end
  end

  private
    def fill_surrounding_tiles(grid, tiles)
      tiles.each do |position, content|
        tile = grid.tiles.find_by!(position:)
        tile.update!(content.except(:tiles))

        if content[:tiles]
          fill_surrounding_tiles tile.drill, content[:tiles]
        end
      end
    end
end

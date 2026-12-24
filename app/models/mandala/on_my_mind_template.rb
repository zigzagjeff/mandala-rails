# The filled-in mandala a guest starts with, and the one the front page shows.
# Everything in it is public: it ships in this repo and to every visitor.
class Mandala::OnMyMindTemplate < Mandala::Template
  TITLE = "On my mind"

  SURROUNDING_TILES = {
    0 => {
      title: "Iowa politics",
      body: %q(<p>I wanted to ask real questions about political money in Iowa, so I rebuilt the public filings from 2003 to 2026 into a database that can answer them.</p><p><a href="https://github.com/zigzagjeff/polk-county-graph">See the Polk County graph</a></p>)
    },
    1 => {
      title: "Mandala",
      body: %q(<p>This app. Go back and click the ring around this square to see why I built it.</p><p><a href="https://github.com/zigzagjeff/mandala-rails">Read the code</a></p>),
      tiles: {
        0 => {
          title: "The problem",
          body: "<p>I'm a visual thinker, and I struggle to make sense of my thoughts through text. Mind maps have never worked for me.</p>"
        },
        1 => {
          title: "A street address",
          body: "<p>I built this app to help me process my ideas and give each one a street address.</p>"
        },
        2 => {
          title: "Why nine squares",
          body: "<p>Short-term memory is smaller than we give it credit for: about seven things, plus or minus two. Chunking makes it easier to hold larger ideas.</p>"
        },
        3 => {
          title: "Why it stops here",
          body: "<p>A square opens one more grid, and that's as far as you can drill. A mandala holds 81 squares at most.</p>"
        },
        5 => {
          title: "How I use it",
          body: "<p>I start a mandala called On my mind. Each big project gets a square. Then I open one and write down whatever is on my mind about it.</p>"
        },
        6 => {
          title: "What I left out",
          body: "<p>Image squares and squares that launch other apps. A square is a place to write.</p>"
        },
        7 => {
          title: "How it's built",
          body: "<p>Ruby on Rails and SQLite, on one small server in Helsinki. I direct AI agents that write the code.</p>"
        },
        8 => {
          title: "Not done yet",
          body: %q(<p>If your brain says "this should be like this, instead of like that," let me know: <a href="mailto:jeff@jlintelligence.net">jeff@jlintelligence.net</a></p>)
        }
      }
    },
    2 => {
      title: "How AI thinks",
      body: %q(<p>A short video for people who use AI and want to know what it's doing.</p><p><a href="https://youtu.be/ULPUPTEsn6E">Watch it on YouTube</a></p>)
    },
    3 => {
      title: "Salos Press",
      body: %q(<p>Old books of the Orthodox Church, translated from the Greek, many of them in English for the first time.</p><p><a href="https://salospress.com">Visit Salos Press</a></p>)
    },
    5 => {
      title: "AI mood board",
      body: %q(<p>I wanted to talk to an AI about a moodboard without taking screenshots of it. This one is a single file, and the AI reads the board itself.</p><p><a href="https://github.com/zigzagjeff/AI-interactive-moodboard">Get the moodboard</a></p>)
    },
    6 => {
      title: "Agent memory",
      body: %q(<p>AI agents forget everything between sessions. This plugin for OpenCode gives them a memory that lasts, with a history you can roll back.</p><p><a href="https://github.com/zigzagjeff/opencode-memfs">See the plugin</a></p>)
    },
    7 => {
      title: "Teaching AI",
      body: %q(<p>I build AI systems that ship, and teach your team to run them.</p><p><a href="https://jlintelligence.net">Visit JL Intelligence</a></p>)
    },
    8 => {
      title: "Your idea",
      body: "<p>This square is yours. Click Edit to rename it and write in it. Then go back and click its ring to open it up.</p>"
    }
  }.freeze

  def self.tile_titles
    Grid::POSITIONS.map { |position| SURROUNDING_TILES.dig(position, :title) || TITLE }
  end
end

defmodule ZorkMcp.World.Rooms do
  @moduledoc """
  Room definitions for Zork I.
  """

  alias ZorkMcp.World.Room

  @rooms %{
    west_of_house: %Room{
      id: :west_of_house,
      name: "West of House",
      description: "You are standing in an open field west of a white house, with a boarded front door.",
      long_description: """
      You are standing in an open field west of a white house, with a boarded front door.
      There is a small mailbox here.
      """,
      exits: %{
        north: :north_of_house,
        south: :south_of_house,
        west: :forest_1,
        southwest: :stone_barrow
      },
      objects: [:mailbox],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit, :rsacredbit])
    },

    north_of_house: %Room{
      id: :north_of_house,
      name: "North of House",
      description: "You are facing the north side of a white house. There is no door here, and all the windows are boarded up.",
      long_description: """
      You are facing the north side of a white house. There is no door here,
      and all the windows are boarded up. To the north a narrow path winds
      through the trees.
      """,
      exits: %{
        west: :west_of_house,
        east: :behind_house,
        north: :forest_path
      },
      objects: [],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    south_of_house: %Room{
      id: :south_of_house,
      name: "South of House",
      description: "You are facing the south side of a white house. There is no door here, and all the windows are boarded.",
      long_description: """
      You are facing the south side of a white house. There is no door here,
      and all the windows are boarded.
      """,
      exits: %{
        west: :west_of_house,
        east: :behind_house,
        south: :forest_2
      },
      objects: [],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    behind_house: %Room{
      id: :behind_house,
      name: "Behind House",
      description: "You are behind the white house. A path leads into the forest to the east. In one corner of the house there is a small window which is slightly ajar.",
      long_description: """
      You are behind the white house. A path leads into the forest to the east.
      In one corner of the house there is a small window which is slightly ajar.
      """,
      exits: %{
        north: :north_of_house,
        south: :south_of_house,
        east: :clearing,
        west: {:conditional, :kitchen, :window_open, "The window is closed."},
        in: {:conditional, :kitchen, :window_open, "The window is closed."}
      },
      objects: [:window],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    kitchen: %Room{
      id: :kitchen,
      name: "Kitchen",
      description: "You are in the kitchen of the white house. A table seems to have been used recently for the preparation of food.",
      long_description: """
      You are in the kitchen of the white house. A table seems to have been used
      recently for the preparation of food. A passage leads to the west and a dark
      staircase can be seen leading upward. A dark chimney leads down and to the
      east is a small window which is open.
      """,
      exits: %{
        west: :living_room,
        up: :attic,
        east: :behind_house,
        out: :behind_house
      },
      objects: [:table, :sack, :bottle],
      flags: MapSet.new([:rlightbit, :rlandbit])
    },

    living_room: %Room{
      id: :living_room,
      name: "Living Room",
      description: "You are in the living room. There is a doorway to the east, a wooden door with strange gothic lettering to the west, which appears to be nailed shut, a trophy case, and a large oriental rug in the center of the room.",
      long_description: """
      You are in the living room. There is a doorway to the east, a wooden door
      with strange gothic lettering to the west, which appears to be nailed shut,
      a trophy case, and a large oriental rug in the center of the room.
      Above the trophy case hangs an elvish sword of great antiquity.
      """,
      exits: %{
        east: :kitchen,
        down: {:conditional, :cellar, :trapdoor_open, "The rug is covering something."}
      },
      objects: [:trophy_case, :sword, :rug, :trapdoor, :lamp],
      flags: MapSet.new([:rlightbit, :rlandbit, :rsacredbit])
    },

    attic: %Room{
      id: :attic,
      name: "Attic",
      description: "This is the attic. The only exit is a stairway leading down.",
      long_description: """
      This is the attic. The only exit is a stairway leading down. A large
      coil of rope is lying in the corner. On a table is a nasty-looking knife.
      """,
      exits: %{
        down: :kitchen
      },
      objects: [:rope, :knife],
      flags: MapSet.new([:rlightbit, :rlandbit])
    },

    cellar: %Room{
      id: :cellar,
      name: "Cellar",
      description: "You are in a dark and damp cellar with a narrow passageway leading north, and a crawlway to the south.",
      long_description: """
      You are in a dark and damp cellar with a narrow passageway leading north,
      and a crawlway to the south. To the west is the bottom of a steep metal
      ramp which is unclimbable.
      """,
      exits: %{
        up: {:conditional, :living_room, :trapdoor_open, "The trapdoor is closed."},
        north: :troll_room,
        south: :east_of_chasm
      },
      objects: [],
      flags: MapSet.new([:rlandbit])  # No light!
    },

    troll_room: %Room{
      id: :troll_room,
      name: "The Troll Room",
      description: "This is a small room with passages to the east and south and a forbidding hole leading west.",
      long_description: """
      This is a small room with passages to the east and south and a forbidding
      hole leading west. Bloodstains and deep scratches (perhaps made by stroge
      claws) mar the walls.
      """,
      exits: %{
        south: :cellar,
        east: :east_west_passage,
        west: :maze_1
      },
      objects: [:troll],
      flags: MapSet.new([:rlandbit])  # No light!
    },

    forest_1: %Room{
      id: :forest_1,
      name: "Forest",
      description: "This is a forest, with trees in all directions. To the east, there appears to be sunlight.",
      long_description: """
      This is a forest, with trees in all directions. To the east, there
      appears to be sunlight.
      """,
      exits: %{
        east: :west_of_house,
        west: :forest_2,
        north: :clearing
      },
      objects: [],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    forest_2: %Room{
      id: :forest_2,
      name: "Forest",
      description: "This is a dimly lit forest, with large trees all around.",
      long_description: """
      This is a dimly lit forest, with large trees all around.
      """,
      exits: %{
        north: :south_of_house,
        east: :forest_1,
        south: :forest_3
      },
      objects: [],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    forest_3: %Room{
      id: :forest_3,
      name: "Forest",
      description: "This is a large forest, with trees obstructing all views except to the east, where a clearing can be seen.",
      long_description: """
      This is a large forest, with trees obstructing all views except to the
      east, where a clearing can be seen through the thick foliage.
      """,
      exits: %{
        north: :forest_2,
        east: :clearing,
        south: :canyon_view
      },
      objects: [],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    clearing: %Room{
      id: :clearing,
      name: "Clearing",
      description: "You are in a clearing, with a forest surrounding you on all sides. A path leads south.",
      long_description: """
      You are in a clearing, with a forest surrounding you on all sides. A
      path leads south.
      """,
      exits: %{
        west: :behind_house,
        south: :forest_3,
        north: :forest_1
      },
      objects: [:leaves],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    forest_path: %Room{
      id: :forest_path,
      name: "Forest Path",
      description: "This is a path winding through a dimly lit forest. The path heads north-south here.",
      long_description: """
      This is a path winding through a dimly lit forest. The path heads
      north-south here. One particularly large tree with some low branches
      stands at the edge of the path.
      """,
      exits: %{
        south: :north_of_house,
        north: :clearing,
        up: :up_a_tree
      },
      objects: [],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    up_a_tree: %Room{
      id: :up_a_tree,
      name: "Up a Tree",
      description: "You are about 10 feet above the ground nestled among some large branches. The nearest branch above you is out of reach.",
      long_description: """
      You are about 10 feet above the ground nestled among some large branches.
      The nearest branch above you is above your reach. Beside you on the
      branch is a small bird's nest.
      """,
      exits: %{
        down: :forest_path
      },
      objects: [:nest, :egg],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    stone_barrow: %Room{
      id: :stone_barrow,
      name: "Stone Barrow",
      description: "You are standing in front of a massive barrow of stone. A narrow opening leads into the darkness within.",
      long_description: """
      You are standing in front of a massive barrow of stone. In the east face
      is a huge stone door which is open. A narrow opening leads into the
      darkness within.
      """,
      exits: %{
        northeast: :west_of_house,
        west: :inside_barrow
      },
      objects: [],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    inside_barrow: %Room{
      id: :inside_barrow,
      name: "Inside the Barrow",
      description: "You are inside an ancient barrow. The entrance is to the east.",
      long_description: """
      You are inside an ancient barrow. The entrance to the east is the only
      exit. A huge stone slab forms the ceiling.
      """,
      exits: %{
        east: :stone_barrow
      },
      objects: [],
      flags: MapSet.new([:rlandbit])  # No light
    },

    canyon_view: %Room{
      id: :canyon_view,
      name: "Canyon View",
      description: "You are at the top of the Great Canyon on its west wall. From here there is a marvelous view of the canyon and parts of the Frigid River below.",
      long_description: """
      You are at the top of the Great Canyon on its west wall. From here there
      is a marvelous view of the canyon and parts of the Frigid River below.
      Across the canyon, the walls of the White Cliffs join the mighty ramparts
      of the Flathead Mountains to the east.
      """,
      exits: %{
        north: :forest_3,
        west: :forest_2
      },
      objects: [],
      flags: MapSet.new([:rlightbit, :rlandbit, :rairbit])
    },

    east_of_chasm: %Room{
      id: :east_of_chasm,
      name: "East of Chasm",
      description: "You are on the east edge of a chasm, the bottom of which cannot be seen. A narrow passage leads north, and the path you are on continues to the east.",
      long_description: """
      You are on the east edge of a chasm, the bottom of which cannot be seen.
      A narrow passage leads north, and the path you are on continues to the east.
      """,
      exits: %{
        north: :cellar,
        east: :gallery
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    gallery: %Room{
      id: :gallery,
      name: "Gallery",
      description: "This is an art gallery. Most of the paintings have been stolen by the vandals, but one painting remains.",
      long_description: """
      This is an art gallery. Most of the paintings have been stolen by vandals,
      but one particularly offensive one, of a hellhound, remains. A doorway
      leads south, and a corridor goes west.
      """,
      exits: %{
        west: :east_of_chasm,
        south: :studio
      },
      objects: [:painting],
      flags: MapSet.new([:rlandbit])
    },

    studio: %Room{
      id: :studio,
      name: "Studio",
      description: "This is what appears to have been an artist's studio. The walls and floors are splattered with paint of many colors.",
      long_description: """
      This is what appears to have been an artist's studio. The walls and floors
      are splattered with paint of many colors. The artist seems to have been
      a careless person. A ladder leads up to a loft.
      """,
      exits: %{
        north: :gallery,
        up: :loft
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    loft: %Room{
      id: :loft,
      name: "Loft",
      description: "This is a dusty loft, probably used by the artist for storage.",
      long_description: """
      This is a dusty loft, probably used by the artist for storage. The only
      exit is down.
      """,
      exits: %{
        down: :studio
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    east_west_passage: %Room{
      id: :east_west_passage,
      name: "East-West Passage",
      description: "This is a narrow east-west passage. There is a narrow stairway leading down at the north end of the room.",
      long_description: """
      This is a narrow east-west passage. There is a narrow stairway leading
      down at the north end of the room.
      """,
      exits: %{
        west: :troll_room,
        east: :round_room,
        down: :chasm
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    round_room: %Room{
      id: :round_room,
      name: "Round Room",
      description: "This is a circular stone room with passages in all directions. Several huge rocks are lying around the room.",
      long_description: """
      This is a circular stone room with passages in all directions. Several
      huge rocks are lying around the room.
      """,
      exits: %{
        west: :east_west_passage,
        north: :north_south_passage,
        south: :south_passage,
        east: :loud_room
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    maze_1: %Room{
      id: :maze_1,
      name: "Maze",
      description: "You are in a maze of twisty little passages, all alike.",
      exits: %{
        east: :troll_room,
        north: :maze_2,
        west: :maze_3
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    maze_2: %Room{
      id: :maze_2,
      name: "Maze",
      description: "You are in a maze of twisty little passages, all alike.",
      exits: %{
        south: :maze_1,
        east: :maze_3,
        down: :maze_4
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    maze_3: %Room{
      id: :maze_3,
      name: "Maze",
      description: "You are in a maze of twisty little passages, all alike.",
      exits: %{
        west: :maze_2,
        north: :maze_4,
        up: :maze_1
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    maze_4: %Room{
      id: :maze_4,
      name: "Maze",
      description: "You are in a maze of twisty little passages, all alike.",
      exits: %{
        south: :maze_3,
        up: :maze_2,
        west: :dead_end
      },
      objects: [:skeleton, :rusty_knife, :bag_of_coins],
      flags: MapSet.new([:rlandbit])
    },

    dead_end: %Room{
      id: :dead_end,
      name: "Dead End",
      description: "You have come to a dead end in the maze.",
      exits: %{
        east: :maze_4
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    chasm: %Room{
      id: :chasm,
      name: "Chasm",
      description: "A chasm runs southwest to northeast. You are on a narrow ledge at the west side of the chasm.",
      long_description: """
      A chasm runs southwest to northeast. You are on a narrow ledge at the
      west side of the chasm.
      """,
      exits: %{
        up: :east_west_passage,
        northeast: :reservoir_south
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    north_south_passage: %Room{
      id: :north_south_passage,
      name: "N-S Passage",
      description: "This is a high north-south passage, which forks to the northeast.",
      exits: %{
        south: :round_room,
        north: :deep_canyon,
        northeast: :mirror_room_north
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    south_passage: %Room{
      id: :south_passage,
      name: "South Passage",
      description: "This is a long and gloomy passage. There is an exit to the north, and a doorway into a dim room.",
      exits: %{
        north: :round_room,
        west: :temple
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    loud_room: %Room{
      id: :loud_room,
      name: "Loud Room",
      description: "This is a large room with a ceiling which cannot be detected from the ground. There is a narrow passage from east to west and a stone stairway leading upward.",
      long_description: """
      This is a large room with a ceiling which cannot be detected from the
      ground. There is a narrow passage from east to west and a stone stairway
      leading upward. The room is deafeningly loud with an echoing noise.
      """,
      exits: %{
        west: :round_room,
        east: :damp_cave,
        up: :reservoir_south
      },
      objects: [:platinum_bar],
      flags: MapSet.new([:rlandbit])
    },

    deep_canyon: %Room{
      id: :deep_canyon,
      name: "Deep Canyon",
      description: "You are on the south edge of a deep canyon. Passages lead off to the south, east, and northwest.",
      exits: %{
        south: :north_south_passage,
        east: :dam_base,
        northwest: :reservoir
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    mirror_room_north: %Room{
      id: :mirror_room_north,
      name: "Mirror Room",
      description: "You are in a large square room with tall ceilings. On the south wall is an enormous mirror which fills the entire wall.",
      long_description: """
      You are in a large square room with tall ceilings. On the south wall is
      an enormous mirror which fills the entire wall. Passages leave to the
      north, east, and southwest.
      """,
      exits: %{
        southwest: :north_south_passage,
        north: :cold_passage,
        east: :cave
      },
      objects: [:mirror],
      flags: MapSet.new([:rlandbit])
    },

    temple: %Room{
      id: :temple,
      name: "Temple",
      description: "This is the north end of a large temple. On the east wall is an ancient inscription, which appears to say 'Languid and cold the waters flow'.",
      long_description: """
      This is the north end of a large temple. On the east wall is an ancient
      inscription, which appears to say "Languid and cold the waters flow".
      Passages leave to the north and east.
      """,
      exits: %{
        east: :south_passage,
        south: :altar
      },
      objects: [],
      flags: MapSet.new([:rlandbit, :rsacredbit])
    },

    altar: %Room{
      id: :altar,
      name: "Altar",
      description: "This is the south end of a large temple. In front of you is what appears to be an altar.",
      long_description: """
      This is the south end of a large temple. In front of you is what appears
      to be an altar. On the altar is a large black book, open to page 569.
      """,
      exits: %{
        north: :temple
      },
      objects: [:black_book, :candles],
      flags: MapSet.new([:rlandbit, :rsacredbit])
    },

    damp_cave: %Room{
      id: :damp_cave,
      name: "Damp Cave",
      description: "This is a small damp cave. The ceiling is dripping and water runs along the floor. A passage leads west.",
      exits: %{
        west: :loud_room,
        east: :white_cliffs_beach
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    white_cliffs_beach: %Room{
      id: :white_cliffs_beach,
      name: "White Cliffs Beach",
      description: "You are on a narrow beach at the base of the White Cliffs. Passages lead north and east.",
      exits: %{
        west: :damp_cave,
        north: :white_cliffs_north
      },
      objects: [],
      flags: MapSet.new([:rlandbit, :rlightbit])
    },

    white_cliffs_north: %Room{
      id: :white_cliffs_north,
      name: "White Cliffs Beach (North)",
      description: "You are on a narrow sandy beach at the base of the White Cliffs.",
      exits: %{
        south: :white_cliffs_beach
      },
      objects: [:buoy],
      flags: MapSet.new([:rlandbit, :rlightbit])
    },

    dam_base: %Room{
      id: :dam_base,
      name: "Dam Base",
      description: "You are at the base of Flood Control Dam #3, which looms above you and to the north.",
      long_description: """
      You are at the base of Flood Control Dam #3, which looms above you and
      to the north. The river Frigid is flowing by here. Along the river are
      White Cliffs which seem to stretch for miles.
      """,
      exits: %{
        west: :deep_canyon,
        north: :dam
      },
      objects: [],
      flags: MapSet.new([:rlandbit, :rlightbit])
    },

    dam: %Room{
      id: :dam,
      name: "Dam",
      description: "You are standing on the top of the Flood Control Dam #3, which was quite a feat of engineering in its day.",
      long_description: """
      You are standing on the top of the Flood Control Dam #3, which was quite
      a feat of engineering in its day. To the north, south, and east are a
      lake and river. A control panel is on the north wall of the structure.
      """,
      exits: %{
        south: :dam_base,
        north: :dam_lobby,
        east: :deep_canyon
      },
      objects: [:control_panel],
      flags: MapSet.new([:rlandbit, :rlightbit])
    },

    dam_lobby: %Room{
      id: :dam_lobby,
      name: "Dam Lobby",
      description: "This room appears to have been the waiting area for the dam's control room. There is a reception desk at the north end of the room.",
      exits: %{
        south: :dam,
        north: :maintenance_room,
        east: :reservoir_south
      },
      objects: [:guidebook, :matchbook],
      flags: MapSet.new([:rlandbit])
    },

    maintenance_room: %Room{
      id: :maintenance_room,
      name: "Maintenance Room",
      description: "This is what appears to have been the maintenance room of the dam. Exits lead to the south and west.",
      exits: %{
        south: :dam_lobby,
        west: :reservoir_north
      },
      objects: [:wrench, :screwdriver],
      flags: MapSet.new([:rlandbit])
    },

    reservoir_south: %Room{
      id: :reservoir_south,
      name: "Reservoir South",
      description: "You are at the south end of a large reservoir. A channel runs to the south.",
      exits: %{
        north: :reservoir,
        down: :loud_room,
        southwest: :chasm,
        west: :dam_lobby
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    reservoir: %Room{
      id: :reservoir,
      name: "Reservoir",
      description: "You are on the large reservoir. The water is quite deep here.",
      exits: %{
        south: :reservoir_south,
        north: :reservoir_north,
        southeast: :deep_canyon
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    reservoir_north: %Room{
      id: :reservoir_north,
      name: "Reservoir North",
      description: "You are at the north end of the reservoir. A passage leads north and a stairway leads down.",
      exits: %{
        south: :reservoir,
        east: :maintenance_room,
        down: :atlantis_room
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    atlantis_room: %Room{
      id: :atlantis_room,
      name: "Atlantis Room",
      description: "This is an ancient room, long disused. A stairway leads upward.",
      long_description: """
      This is an ancient room, long disused. A stairway leads upward. On the
      walls are murals depicting long-forgotten scenes.
      """,
      exits: %{
        up: :reservoir_north,
        south: :cave
      },
      objects: [:trident],
      flags: MapSet.new([:rlandbit])
    },

    cave: %Room{
      id: :cave,
      name: "Cave",
      description: "This is a tiny cave. There is an opening to the north and a dark hole in the floor.",
      exits: %{
        north: :atlantis_room,
        west: :mirror_room_north
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    cold_passage: %Room{
      id: :cold_passage,
      name: "Cold Passage",
      description: "This is a cold and damp passage. There is a strange noise here, as of something large breathing.",
      exits: %{
        south: :mirror_room_north,
        west: :slide_room
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    },

    slide_room: %Room{
      id: :slide_room,
      name: "Slide Room",
      description: "This is a small room with a slide which spirals down out of sight. A passage leads north.",
      exits: %{
        east: :cold_passage
      },
      objects: [],
      flags: MapSet.new([:rlandbit])
    }
  }

  @doc "Get a room by ID"
  def get(room_id) do
    Map.get(@rooms, room_id)
  end

  @doc "Get all room IDs"
  def all_room_ids do
    Map.keys(@rooms)
  end

  @doc "Check if room exists"
  def exists?(room_id) do
    Map.has_key?(@rooms, room_id)
  end
end

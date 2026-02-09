defmodule ZorkMcp.World.Objects do
  @moduledoc """
  Object definitions for Zork I.
  """

  alias ZorkMcp.World.Object

  @objects %{
    # === WEST OF HOUSE ===
    mailbox: %Object{
      id: :mailbox,
      name: "small mailbox",
      synonyms: ["mailbox", "box"],
      description: "It's a small mailbox.",
      initial_location: :west_of_house,
      capacity: 10,
      flags: MapSet.new([:contbit, :openablebit]),
      contents: [:leaflet]
    },

    leaflet: %Object{
      id: :leaflet,
      name: "leaflet",
      synonyms: ["paper", "leaflet", "flyer"],
      description: "A small leaflet.",
      text: """
      WELCOME TO ZORK!

      ZORK is a game of adventure, danger, and low cunning. In it you will
      explore some of the most amazing territory ever seen by mortals. No
      computer should be without one!
      """,
      initial_location: :mailbox,
      size: 2,
      flags: MapSet.new([:takebit, :readbit])
    },

    # === BEHIND HOUSE ===
    window: %Object{
      id: :window,
      name: "window",
      synonyms: ["window"],
      description: "The window is slightly ajar, but not enough to get through.",
      first_description: "In one corner of the house there is a small window which is slightly ajar.",
      initial_location: :behind_house,
      flags: MapSet.new([:openablebit])
    },

    # === KITCHEN ===
    table: %Object{
      id: :table,
      name: "table",
      synonyms: ["table"],
      description: "A wooden table with a bottle and sack on it.",
      initial_location: :kitchen,
      flags: MapSet.new([:surfacebit]),
      capacity: 50
    },

    sack: %Object{
      id: :sack,
      name: "brown sack",
      synonyms: ["sack", "bag", "brown sack"],
      description: "A brown sack, smelling of hot peppers.",
      initial_location: :kitchen,
      size: 9,
      capacity: 9,
      flags: MapSet.new([:takebit, :contbit, :openablebit]),
      contents: [:lunch, :garlic]
    },

    lunch: %Object{
      id: :lunch,
      name: "lunch",
      synonyms: ["lunch", "food", "hot peppers", "peppers"],
      description: "A hot pepper sandwich.",
      initial_location: :sack,
      size: 4,
      flags: MapSet.new([:takebit, :foodbit])
    },

    garlic: %Object{
      id: :garlic,
      name: "clove of garlic",
      synonyms: ["garlic", "clove"],
      description: "A clove of garlic.",
      initial_location: :sack,
      size: 2,
      flags: MapSet.new([:takebit, :foodbit])
    },

    bottle: %Object{
      id: :bottle,
      name: "glass bottle",
      synonyms: ["bottle", "glass bottle"],
      description: "A clear glass bottle.",
      initial_location: :kitchen,
      size: 5,
      capacity: 4,
      flags: MapSet.new([:takebit, :contbit, :openablebit]),
      contents: [:water]
    },

    water: %Object{
      id: :water,
      name: "quantity of water",
      synonyms: ["water"],
      description: "Some water.",
      initial_location: :bottle,
      size: 3,
      flags: MapSet.new([:takebit, :drinkbit])
    },

    # === LIVING ROOM ===
    trophy_case: %Object{
      id: :trophy_case,
      name: "trophy case",
      synonyms: ["case", "trophy case"],
      description: "A glass-fronted trophy case. It appears to be empty.",
      initial_location: :living_room,
      capacity: 100,
      flags: MapSet.new([:contbit, :openablebit, :surfacebit])
    },

    sword: %Object{
      id: :sword,
      name: "elvish sword",
      synonyms: ["sword", "blade", "elvish sword", "elf sword"],
      description: "This is an ancient elvish sword of great antiquity.",
      first_description: "Above the trophy case hangs an elvish sword of great antiquity.",
      initial_location: :living_room,
      size: 10,
      value: 0,
      flags: MapSet.new([:takebit, :weaponbit])
    },

    lamp: %Object{
      id: :lamp,
      name: "brass lantern",
      synonyms: ["lamp", "lantern", "brass lantern", "brass lamp"],
      description: "A battery-powered brass lantern.",
      first_description: "A battery-powered brass lantern is on the trophy case.",
      initial_location: :living_room,
      size: 15,
      flags: MapSet.new([:takebit, :lightbit])
    },

    rug: %Object{
      id: :rug,
      name: "oriental rug",
      synonyms: ["rug", "carpet", "oriental rug"],
      description: "A large oriental rug lies in the center of the room.",
      first_description: "A large oriental rug in the center of the room.",
      initial_location: :living_room,
      flags: MapSet.new([])  # Special handling needed
    },

    trapdoor: %Object{
      id: :trapdoor,
      name: "trap door",
      synonyms: ["trapdoor", "trap door", "door", "hatch"],
      description: "A closed trap door.",
      initial_location: :living_room,
      flags: MapSet.new([:doorbit, :openablebit, :invisiblebit])  # Hidden until rug moved
    },

    # === ATTIC ===
    rope: %Object{
      id: :rope,
      name: "coil of rope",
      synonyms: ["rope", "coil"],
      description: "A large coil of rope.",
      first_description: "A large coil of rope is lying in the corner.",
      initial_location: :attic,
      size: 10,
      flags: MapSet.new([:takebit])
    },

    knife: %Object{
      id: :knife,
      name: "nasty knife",
      synonyms: ["knife", "nasty knife"],
      description: "A nasty-looking knife.",
      first_description: "On a table is a nasty-looking knife.",
      initial_location: :attic,
      size: 5,
      flags: MapSet.new([:takebit, :weaponbit])
    },

    # === UP A TREE ===
    nest: %Object{
      id: :nest,
      name: "bird's nest",
      synonyms: ["nest", "bird nest", "bird's nest"],
      description: "A small bird's nest.",
      first_description: "Beside you on the branch is a small bird's nest.",
      initial_location: :up_a_tree,
      size: 5,
      capacity: 5,
      flags: MapSet.new([:takebit, :contbit]),
      contents: [:egg]
    },

    egg: %Object{
      id: :egg,
      name: "jewel-encrusted egg",
      synonyms: ["egg", "jewel egg", "jeweled egg", "encrusted egg"],
      description: "A beautiful jewel-encrusted egg.",
      initial_location: :nest,
      size: 4,
      value: 5,
      flags: MapSet.new([:takebit, :contbit, :openablebit])
    },

    # === TROLL ROOM ===
    troll: %Object{
      id: :troll,
      name: "troll",
      synonyms: ["troll"],
      description: "A nasty-looking troll, brandishing a bloody axe, blocks all passages out of the room.",
      first_description: "A nasty-looking troll, brandishing a bloody axe, blocks all passages out of the room.",
      initial_location: :troll_room,
      flags: MapSet.new([:actorbit])  # NPC
    },

    # === CLEARING ===
    leaves: %Object{
      id: :leaves,
      name: "pile of leaves",
      synonyms: ["leaves", "pile"],
      description: "A pile of leaves.",
      initial_location: :clearing,
      size: 25,
      flags: MapSet.new([:takebit])
    },

    # === MAZE ===
    skeleton: %Object{
      id: :skeleton,
      name: "skeleton",
      synonyms: ["skeleton", "bones"],
      description: "A skeleton of some adventurer who met a tragic end.",
      initial_location: :maze_4,
      flags: MapSet.new([])
    },

    rusty_knife: %Object{
      id: :rusty_knife,
      name: "rusty knife",
      synonyms: ["rusty knife", "knife"],
      description: "A rusted and dull knife.",
      initial_location: :maze_4,
      size: 5,
      flags: MapSet.new([:takebit, :weaponbit])
    },

    bag_of_coins: %Object{
      id: :bag_of_coins,
      name: "bag of coins",
      synonyms: ["coins", "bag of coins", "bag"],
      description: "A leather bag filled with gold coins.",
      initial_location: :maze_4,
      size: 10,
      value: 10,
      flags: MapSet.new([:takebit])
    },

    # === GALLERY ===
    painting: %Object{
      id: :painting,
      name: "painting",
      synonyms: ["painting", "picture", "art"],
      description: "A painting of a hellhound. The canvas is partially torn.",
      first_description: "Fortunately there is still one painting hanging on the wall, depicting a hellhound.",
      initial_location: :gallery,
      size: 15,
      value: 4,
      flags: MapSet.new([:takebit])
    },

    # === LOUD ROOM ===
    platinum_bar: %Object{
      id: :platinum_bar,
      name: "platinum bar",
      synonyms: ["bar", "platinum bar", "platinum"],
      description: "A platinum bar, approximately one troy pound.",
      initial_location: :loud_room,
      size: 10,
      value: 10,
      flags: MapSet.new([:takebit])
    },

    # === TEMPLE / ALTAR ===
    black_book: %Object{
      id: :black_book,
      name: "black book",
      synonyms: ["book", "black book"],
      description: "A large black book, open to page 569.",
      text: """
      Commandment #12592

      Oh ye who go about saying unto each: "Hello sailor":
      Dost thou know the magnitude of thy sin before the gods?
      Yea, verily, thou shalt be cast into the pit of hell,
      the place which is devoid of any light.
      """,
      initial_location: :altar,
      size: 10,
      flags: MapSet.new([:takebit, :readbit])
    },

    candles: %Object{
      id: :candles,
      name: "pair of candles",
      synonyms: ["candles", "candle"],
      description: "A pair of candles.",
      initial_location: :altar,
      size: 5,
      flags: MapSet.new([:takebit, :lightbit])
    },

    # === DAM AREA ===
    control_panel: %Object{
      id: :control_panel,
      name: "control panel",
      synonyms: ["panel", "control panel", "controls"],
      description: "A control panel with a green button and a brown button.",
      initial_location: :dam,
      flags: MapSet.new([])  # Special handling
    },

    guidebook: %Object{
      id: :guidebook,
      name: "Zork guidebook",
      synonyms: ["guidebook", "guide", "book"],
      description: "A well-worn guidebook to the Great Underground Empire.",
      text: """
      A GUIDE TO THE GREAT UNDERGROUND EMPIRE

      Volume I: A History

      Congratulations, adventurer! You have found the famous Guidebook to the
      Great Underground Empire. This document contains vital information for
      exploration of the underground.

      The dungeon has many treasures. Return them to the trophy case for points.
      Beware of the grue! The grue is a sinister, lurking presence in the dark
      places of the earth. Its favorite diet is adventurers.
      """,
      initial_location: :dam_lobby,
      size: 5,
      flags: MapSet.new([:takebit, :readbit])
    },

    matchbook: %Object{
      id: :matchbook,
      name: "matchbook",
      synonyms: ["matchbook", "matches", "match"],
      description: "A matchbook with a few matches remaining.",
      initial_location: :dam_lobby,
      size: 2,
      flags: MapSet.new([:takebit])
    },

    wrench: %Object{
      id: :wrench,
      name: "wrench",
      synonyms: ["wrench", "tool"],
      description: "A large wrench.",
      initial_location: :maintenance_room,
      size: 10,
      flags: MapSet.new([:takebit, :toolbit])
    },

    screwdriver: %Object{
      id: :screwdriver,
      name: "screwdriver",
      synonyms: ["screwdriver"],
      description: "A screwdriver with a wooden handle.",
      initial_location: :maintenance_room,
      size: 5,
      flags: MapSet.new([:takebit, :toolbit])
    },

    # === WHITE CLIFFS ===
    buoy: %Object{
      id: :buoy,
      name: "red buoy",
      synonyms: ["buoy", "red buoy"],
      description: "A red buoy is floating in the water near the shore.",
      initial_location: :white_cliffs_north,
      size: 10,
      flags: MapSet.new([:takebit, :contbit]),
      contents: [:emerald]
    },

    emerald: %Object{
      id: :emerald,
      name: "large emerald",
      synonyms: ["emerald", "gem"],
      description: "A large emerald, worth a fortune.",
      initial_location: :buoy,
      size: 5,
      value: 5,
      flags: MapSet.new([:takebit])
    },

    # === ATLANTIS ===
    trident: %Object{
      id: :trident,
      name: "crystal trident",
      synonyms: ["trident", "crystal trident"],
      description: "A beautiful crystal trident.",
      first_description: "On the shore lies a beautiful crystal trident.",
      initial_location: :atlantis_room,
      size: 20,
      value: 4,
      flags: MapSet.new([:takebit, :weaponbit])
    },

    # === MIRROR ROOM ===
    mirror: %Object{
      id: :mirror,
      name: "mirror",
      synonyms: ["mirror"],
      description: "An enormous mirror fills the south wall.",
      initial_location: :mirror_room_north,
      flags: MapSet.new([])  # Can't take
    }
  }

  @doc "Get an object by ID"
  def get(object_id) do
    Map.get(@objects, object_id)
  end

  @doc "Get all object IDs"
  def all_object_ids do
    Map.keys(@objects)
  end

  @doc "Check if object exists"
  def exists?(object_id) do
    Map.has_key?(@objects, object_id)
  end

  @doc "Find objects by location"
  def at_location(location) do
    @objects
    |> Map.values()
    |> Enum.filter(&(&1.initial_location == location))
  end

  @doc "Find an object by name (case insensitive)"
  def find_by_name(name) do
    name_lower = String.downcase(name)

    @objects
    |> Map.values()
    |> Enum.find(fn obj ->
      String.downcase(obj.name) == name_lower or
        Enum.any?(obj.synonyms, &(String.downcase(&1) == name_lower))
    end)
  end
end

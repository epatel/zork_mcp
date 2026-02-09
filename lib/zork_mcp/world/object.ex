defmodule ZorkMcp.World.Object do
  @moduledoc """
  Object structure and behavior for Zork world.
  """

  defstruct [
    :id,
    :name,
    synonyms: [],
    description: "",
    first_description: nil,
    text: nil,
    initial_location: :nowhere,
    capacity: nil,
    size: 5,
    value: 0,
    flags: MapSet.new(),
    contents: []
  ]

  @type t :: %__MODULE__{
    id: atom(),
    name: String.t(),
    synonyms: [String.t()],
    description: String.t(),
    first_description: String.t() | nil,
    text: String.t() | nil,
    initial_location: atom() | :inventory | :nowhere,
    capacity: non_neg_integer() | nil,
    size: non_neg_integer(),
    value: non_neg_integer(),
    flags: MapSet.t(atom()),
    contents: [atom()]
  }

  # Object flags:
  # :takebit - can be picked up
  # :openbit - is currently open
  # :openablebit - can be opened/closed
  # :onbit - is turned on
  # :lightbit - provides light when on
  # :contbit - is a container
  # :surfacebit - is a surface
  # :readbit - can be read
  # :doorbit - is a door
  # :lockedbit - is locked
  # :weaponbit - is a weapon
  # :toolbit - is a tool
  # :foodbit - is edible
  # :drinkbit - is drinkable
  # :burnablebit - can burn
  # :invisiblebit - hidden from room description
  # :touchbit - has been interacted with

  @doc "Check if object can be taken"
  def takeable?(object) do
    MapSet.member?(object.flags, :takebit)
  end

  @doc "Check if object is a container"
  def container?(object) do
    MapSet.member?(object.flags, :contbit)
  end

  @doc "Check if object can be opened"
  def openable?(object) do
    MapSet.member?(object.flags, :openablebit)
  end

  @doc "Check if object is open"
  def open?(object, state) do
    # Check state override first, then default flags
    case ZorkMcp.Game.State.object_flag?(state, object.id, :openbit) do
      true -> true
      false ->
        # Check if it's inherently open
        MapSet.member?(object.flags, :openbit)
    end
  end

  @doc "Check if object is a light source"
  def light_source?(object) do
    MapSet.member?(object.flags, :lightbit)
  end

  @doc "Check if object is on"
  def on?(object, state) do
    ZorkMcp.Game.State.object_flag?(state, object.id, :onbit)
  end

  @doc "Check if object is readable"
  def readable?(object) do
    MapSet.member?(object.flags, :readbit) or object.text != nil
  end

  @doc "Check if object is a weapon"
  def weapon?(object) do
    MapSet.member?(object.flags, :weaponbit)
  end

  @doc "Check if object matches a name"
  def matches_name?(object, name) do
    name_lower = String.downcase(name)
    String.downcase(object.name) == name_lower or
      Enum.any?(object.synonyms, &(String.downcase(&1) == name_lower))
  end

  @doc "Get description for room listing"
  def room_description(object) do
    if object.first_description do
      object.first_description
    else
      "There is a #{object.name} here."
    end
  end
end

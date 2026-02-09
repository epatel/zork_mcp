defmodule ZorkMcp.World.Room do
  @moduledoc """
  Room structure and behavior for Zork world.
  """

  defstruct [
    :id,
    :name,
    :description,
    :long_description,
    exits: %{},
    objects: [],
    flags: MapSet.new([:rlandbit])
  ]

  @type direction :: :north | :south | :east | :west | :up | :down |
                     :northeast | :northwest | :southeast | :southwest |
                     :in | :out

  @type exit_target :: atom() | {:conditional, atom(), (map() -> boolean()), String.t()}

  @type t :: %__MODULE__{
    id: atom(),
    name: String.t(),
    description: String.t(),
    long_description: String.t() | nil,
    exits: %{direction() => exit_target()},
    objects: [atom()],
    flags: MapSet.t(atom())
  }

  # Room flags
  # :rlightbit - naturally lit
  # :rlandbit - land area (not water)
  # :rairbit - outdoors
  # :rsacredbit - thief won't steal here

  @doc "Check if room is naturally lit"
  def lit?(room) do
    MapSet.member?(room.flags, :rlightbit)
  end

  @doc "Check if room is outdoors"
  def outdoors?(room) do
    MapSet.member?(room.flags, :rairbit)
  end

  @doc "Get exit for a direction"
  def get_exit(room, direction) do
    Map.get(room.exits, direction)
  end

  @doc "Get all available directions"
  def available_exits(room) do
    Map.keys(room.exits)
  end
end

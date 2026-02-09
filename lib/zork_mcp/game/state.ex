defmodule ZorkMcp.Game.State do
  @moduledoc """
  Game state for a Zork session.
  """

  @max_inventory_weight 100
  @max_score 350
  @initial_lamp_turns 330

  defstruct [
    player_location: :west_of_house,
    inventory: [],
    inventory_weight: 0,
    score: 0,
    moves: 0,
    rooms_visited: MapSet.new(),
    object_states: %{},
    room_states: %{},
    flags: MapSet.new([:game_started]),
    lamp_turns: @initial_lamp_turns,
    verbose: true
  ]

  @type t :: %__MODULE__{
    player_location: atom(),
    inventory: [atom()],
    inventory_weight: non_neg_integer(),
    score: non_neg_integer(),
    moves: non_neg_integer(),
    rooms_visited: MapSet.t(atom()),
    object_states: map(),
    room_states: map(),
    flags: MapSet.t(atom()),
    lamp_turns: non_neg_integer(),
    verbose: boolean()
  }

  @doc "Create new game state"
  def new do
    %__MODULE__{}
  end

  @doc "Get maximum inventory weight"
  def max_inventory_weight, do: @max_inventory_weight

  @doc "Get maximum score"
  def max_score, do: @max_score

  @doc "Check if player has visited a room"
  def visited?(state, room_id) do
    MapSet.member?(state.rooms_visited, room_id)
  end

  @doc "Mark a room as visited"
  def mark_visited(state, room_id) do
    %{state | rooms_visited: MapSet.put(state.rooms_visited, room_id)}
  end

  @doc "Increment move counter"
  def increment_moves(state) do
    %{state | moves: state.moves + 1}
  end

  @doc "Add score"
  def add_score(state, points) do
    %{state | score: min(state.score + points, @max_score)}
  end

  @doc "Check if an object flag is set"
  def object_flag?(state, object_id, flag) do
    case get_in(state.object_states, [object_id, :flags]) do
      nil -> false
      flags -> MapSet.member?(flags, flag)
    end
  end

  @doc "Set an object flag"
  def set_object_flag(state, object_id, flag) do
    current_obj_state = Map.get(state.object_states, object_id, %{})
    current_flags = Map.get(current_obj_state, :flags, MapSet.new())
    new_flags = MapSet.put(current_flags, flag)
    new_obj_state = Map.put(current_obj_state, :flags, new_flags)
    %{state | object_states: Map.put(state.object_states, object_id, new_obj_state)}
  end

  @doc "Clear an object flag"
  def clear_object_flag(state, object_id, flag) do
    current_obj_state = Map.get(state.object_states, object_id, %{})
    current_flags = Map.get(current_obj_state, :flags, MapSet.new())
    new_flags = MapSet.delete(current_flags, flag)
    new_obj_state = Map.put(current_obj_state, :flags, new_flags)
    %{state | object_states: Map.put(state.object_states, object_id, new_obj_state)}
  end

  @doc "Get object location from state (or nil if not overridden)"
  def get_object_location(state, object_id) do
    case Map.get(state.object_states, object_id) do
      nil -> nil
      obj_state -> Map.get(obj_state, :location)
    end
  end

  @doc "Set object location in state"
  def set_object_location(state, object_id, location) do
    current_obj_state = Map.get(state.object_states, object_id, %{})
    new_obj_state = Map.put(current_obj_state, :location, location)
    %{state | object_states: Map.put(state.object_states, object_id, new_obj_state)}
  end

  @doc "Consume lamp fuel"
  def consume_lamp_turn(state) do
    %{state | lamp_turns: max(0, state.lamp_turns - 1)}
  end
end

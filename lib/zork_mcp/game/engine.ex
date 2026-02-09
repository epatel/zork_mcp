defmodule ZorkMcp.Game.Engine do
  @moduledoc """
  Game engine implementing all Zork actions.
  """

  alias ZorkMcp.Game.State
  alias ZorkMcp.World.{Room, Object, Rooms, Objects}

  # Direction aliases
  @direction_map %{
    "n" => :north, "north" => :north,
    "s" => :south, "south" => :south,
    "e" => :east, "east" => :east,
    "w" => :west, "west" => :west,
    "u" => :up, "up" => :up,
    "d" => :down, "down" => :down,
    "ne" => :northeast, "northeast" => :northeast,
    "nw" => :northwest, "northwest" => :northwest,
    "se" => :southeast, "southeast" => :southeast,
    "sw" => :southwest, "southwest" => :southwest,
    "in" => :in, "enter" => :in,
    "out" => :out, "exit" => :out
  }

  # ============================================================
  # LOOK
  # ============================================================

  @doc "Look around the current room"
  def look(state) do
    room = Rooms.get(state.player_location)

    if lit?(state, room) do
      description = build_room_description(room, state)
      new_state = State.mark_visited(state, room.id)
      {:ok, description, new_state}
    else
      {:ok, "It is pitch black. You are likely to be eaten by a grue.", state}
    end
  end

  defp build_room_description(room, state) do
    # Room description
    desc = if state.verbose or not State.visited?(state, room.id) do
      room.long_description || room.description
    else
      room.description
    end

    # Visible objects in room
    visible_objects = get_visible_objects_in_room(room.id, state)
    obj_lines = if visible_objects != [] do
      obj_descriptions = Enum.map(visible_objects, &Object.room_description/1)
      ["" | obj_descriptions]
    else
      []
    end

    # Available exits
    exits = Room.available_exits(room)
             |> Enum.map(&to_string/1)
             |> Enum.join(", ")

    lines = [room.name, "", String.trim(desc)] ++ obj_lines ++ ["", "Obvious exits: #{exits}"]
    Enum.join(lines, "\n")
  end

  # ============================================================
  # MOVE
  # ============================================================

  @doc "Move in a direction"
  def move(state, direction) when is_binary(direction) do
    case normalize_direction(direction) do
      nil ->
        {:error, "I don't understand that direction."}

      dir ->
        room = Rooms.get(state.player_location)

        case Room.get_exit(room, dir) do
          nil ->
            {:error, "You can't go that way."}

          {:conditional, target, condition_key, fail_message} ->
            if check_condition(condition_key, state) do
              do_move(state, target)
            else
              {:error, fail_message}
            end

          target_room ->
            do_move(state, target_room)
        end
    end
  end

  def move(_state, _), do: {:error, "Please specify a direction."}

  defp do_move(state, target_room) do
    new_state = %{state |
      player_location: target_room,
      moves: state.moves + 1
    }

    # Consume lamp fuel if lamp is on
    new_state = maybe_consume_lamp(new_state)

    # Look at the new room
    look(new_state)
  end

  defp normalize_direction(direction) do
    Map.get(@direction_map, String.downcase(String.trim(direction)))
  end

  defp check_condition(:window_open, state) do
    State.object_flag?(state, :window, :openbit)
  end

  defp check_condition(:trapdoor_open, state) do
    State.object_flag?(state, :trapdoor, :openbit) and
      not State.object_flag?(state, :rug, :covering_trapdoor)
  end

  defp check_condition(_, _state), do: true

  # ============================================================
  # TAKE
  # ============================================================

  @doc "Pick up an object"
  def take(state, object_name) when is_binary(object_name) do
    with {:ok, object} <- find_object_here(object_name, state),
         :ok <- can_take?(object),
         :ok <- check_inventory_weight(object, state) do

      new_state = state
                  |> add_to_inventory(object.id)
                  |> State.set_object_location(object.id, :inventory)
                  |> State.increment_moves()

      {:ok, "Taken.", new_state}
    end
  end

  def take(_state, _), do: {:error, "Take what?"}

  defp can_take?(object) do
    if Object.takeable?(object) do
      :ok
    else
      {:error, "You can't take the #{object.name}."}
    end
  end

  defp check_inventory_weight(object, state) do
    new_weight = state.inventory_weight + object.size
    if new_weight <= State.max_inventory_weight() do
      :ok
    else
      {:error, "Your load is too heavy."}
    end
  end

  defp add_to_inventory(state, object_id) do
    %{state |
      inventory: [object_id | state.inventory],
      inventory_weight: state.inventory_weight + Objects.get(object_id).size
    }
  end

  # ============================================================
  # DROP
  # ============================================================

  @doc "Drop an object"
  def drop(state, object_name) when is_binary(object_name) do
    case find_in_inventory(object_name, state) do
      {:ok, object} ->
        new_state = state
                    |> remove_from_inventory(object.id)
                    |> State.set_object_location(object.id, state.player_location)
                    |> State.increment_moves()

        {:ok, "Dropped.", new_state}

      {:error, _} ->
        {:error, "You're not carrying that."}
    end
  end

  def drop(_state, _), do: {:error, "Drop what?"}

  defp remove_from_inventory(state, object_id) do
    object = Objects.get(object_id)
    %{state |
      inventory: List.delete(state.inventory, object_id),
      inventory_weight: state.inventory_weight - object.size
    }
  end

  # ============================================================
  # INVENTORY
  # ============================================================

  @doc "List inventory"
  def inventory(state) do
    if state.inventory == [] do
      {:ok, "You are empty-handed.", state}
    else
      items = state.inventory
              |> Enum.map(&Objects.get/1)
              |> Enum.map(& "  #{&1.name}")
              |> Enum.join("\n")

      {:ok, "You are carrying:\n#{items}", state}
    end
  end

  # ============================================================
  # EXAMINE
  # ============================================================

  @doc "Examine an object"
  def examine(state, object_name) when is_binary(object_name) do
    case find_object_accessible(object_name, state) do
      {:ok, object} ->
        desc = build_examine_description(object, state)
        {:ok, desc, State.increment_moves(state)}

      {:error, _} ->
        {:error, "You can't see any such thing."}
    end
  end

  def examine(_state, _), do: {:error, "Examine what?"}

  defp build_examine_description(object, state) do
    base = [object.description]

    # Show if it's a light source and its status
    light_info = if Object.light_source?(object) do
      status = if Object.on?(object, state), do: "on", else: "off"
      ["The #{object.name} is #{status}."]
    else
      []
    end

    # Show container contents if open
    container_info = if Object.container?(object) and Object.open?(object, state) do
      contents = get_container_contents(object.id, state)
      if contents == [] do
        ["It is empty."]
      else
        items = Enum.map(contents, &"  #{&1.name}") |> Enum.join("\n")
        ["It contains:", items]
      end
    else
      []
    end

    Enum.join(base ++ light_info ++ container_info, "\n")
  end

  # ============================================================
  # OPEN
  # ============================================================

  @doc "Open an object"
  def open(state, object_name) when is_binary(object_name) do
    case find_object_accessible(object_name, state) do
      {:ok, object} ->
        cond do
          not Object.openable?(object) ->
            {:error, "You can't open the #{object.name}."}

          Object.open?(object, state) ->
            {:error, "It is already open."}

          true ->
            new_state = state
                        |> State.set_object_flag(object.id, :openbit)
                        |> State.increment_moves()

            # Check for contents reveal
            contents = get_container_contents(object.id, new_state)
            message = if contents == [] do
              "Opened."
            else
              items = Enum.map(contents, &"  #{&1.name}") |> Enum.join("\n")
              "Opening the #{object.name} reveals:\n#{items}"
            end

            {:ok, message, new_state}
        end

      {:error, _} ->
        {:error, "You can't see any such thing."}
    end
  end

  def open(_state, _), do: {:error, "Open what?"}

  # ============================================================
  # CLOSE
  # ============================================================

  @doc "Close an object"
  def close(state, object_name) when is_binary(object_name) do
    case find_object_accessible(object_name, state) do
      {:ok, object} ->
        cond do
          not Object.openable?(object) ->
            {:error, "You can't close the #{object.name}."}

          not Object.open?(object, state) ->
            {:error, "It is already closed."}

          true ->
            new_state = state
                        |> State.clear_object_flag(object.id, :openbit)
                        |> State.increment_moves()

            {:ok, "Closed.", new_state}
        end

      {:error, _} ->
        {:error, "You can't see any such thing."}
    end
  end

  def close(_state, _), do: {:error, "Close what?"}

  # ============================================================
  # READ
  # ============================================================

  @doc "Read an object"
  def read(state, object_name) when is_binary(object_name) do
    case find_object_accessible(object_name, state) do
      {:ok, object} ->
        if object.text do
          {:ok, String.trim(object.text), State.increment_moves(state)}
        else
          {:error, "There is nothing written on the #{object.name}."}
        end

      {:error, _} ->
        {:error, "You can't see any such thing."}
    end
  end

  def read(_state, _), do: {:error, "Read what?"}

  # ============================================================
  # PUT
  # ============================================================

  @doc "Put an object into/onto a container"
  def put(state, object_name, target_name) when is_binary(object_name) and is_binary(target_name) do
    with {:ok, object} <- find_in_inventory(object_name, state),
         {:ok, target} <- find_object_accessible(target_name, state),
         :ok <- validate_container(target, state) do

      new_state = state
                  |> remove_from_inventory(object.id)
                  |> State.set_object_location(object.id, target.id)
                  |> State.increment_moves()

      # Special handling for trophy case - add score
      new_state = if target.id == :trophy_case and object.value > 0 do
        State.add_score(new_state, object.value)
      else
        new_state
      end

      {:ok, "Done.", new_state}
    end
  end

  def put(_state, _, _), do: {:error, "Put what in what?"}

  defp validate_container(target, state) do
    cond do
      not (Object.container?(target) or MapSet.member?(target.flags, :surfacebit)) ->
        {:error, "You can't put anything in the #{target.name}."}

      Object.container?(target) and not Object.open?(target, state) ->
        {:error, "The #{target.name} is closed."}

      true ->
        :ok
    end
  end

  # ============================================================
  # TURN ON / OFF
  # ============================================================

  @doc "Turn on an object"
  def turn_on(state, object_name) when is_binary(object_name) do
    case find_object_accessible(object_name, state) do
      {:ok, object} ->
        cond do
          not Object.light_source?(object) ->
            {:error, "You can't turn that on."}

          Object.on?(object, state) ->
            {:error, "It is already on."}

          state.lamp_turns <= 0 and object.id == :lamp ->
            {:error, "The lamp has run out of power."}

          true ->
            new_state = state
                        |> State.set_object_flag(object.id, :onbit)
                        |> State.increment_moves()

            {:ok, "The #{object.name} is now on.", new_state}
        end

      {:error, _} ->
        {:error, "You can't see any such thing."}
    end
  end

  def turn_on(_state, _), do: {:error, "Turn on what?"}

  @doc "Turn off an object"
  def turn_off(state, object_name) when is_binary(object_name) do
    case find_object_accessible(object_name, state) do
      {:ok, object} ->
        cond do
          not Object.light_source?(object) ->
            {:error, "You can't turn that off."}

          not Object.on?(object, state) ->
            {:error, "It is already off."}

          true ->
            new_state = state
                        |> State.clear_object_flag(object.id, :onbit)
                        |> State.increment_moves()

            {:ok, "The #{object.name} is now off.", new_state}
        end

      {:error, _} ->
        {:error, "You can't see any such thing."}
    end
  end

  def turn_off(_state, _), do: {:error, "Turn off what?"}

  # ============================================================
  # ATTACK
  # ============================================================

  @doc "Attack a target"
  def attack(state, target_name, weapon_name) when is_binary(target_name) do
    weapon = if weapon_name, do: find_weapon_in_inventory(state), else: find_weapon_in_inventory(state)

    case {find_object_here(target_name, state), weapon} do
      {{:ok, target}, {:ok, weapon_obj}} ->
        if target.id == :troll do
          handle_troll_combat(state, weapon_obj)
        else
          {:error, "I don't think the #{target.name} would appreciate that."}
        end

      {{:ok, _target}, {:error, _}} ->
        {:error, "You don't have a weapon!"}

      {{:error, _}, _} ->
        {:error, "You can't see any such thing."}
    end
  end

  def attack(_state, _, _), do: {:error, "Attack what?"}

  defp find_weapon_in_inventory(state) do
    weapon_id = Enum.find(state.inventory, fn obj_id ->
      obj = Objects.get(obj_id)
      Object.weapon?(obj)
    end)

    if weapon_id do
      {:ok, Objects.get(weapon_id)}
    else
      {:error, "No weapon"}
    end
  end

  defp handle_troll_combat(state, weapon) do
    # Simplified combat - sword always wins eventually
    if weapon.id == :sword do
      new_state = state
                  |> State.set_object_flag(:troll, :deadbit)
                  |> State.increment_moves()

      {:ok, "Your sword slashes through the troll! With a final cry, the troll falls dead.", new_state}
    else
      {:ok, "Your blow bounces off the troll, who laughs at your puny attack.", State.increment_moves(state)}
    end
  end

  # ============================================================
  # WAIT
  # ============================================================

  @doc "Wait for turns to pass"
  def wait(state, turns) when is_integer(turns) and turns > 0 do
    new_state = Enum.reduce(1..turns, state, fn _, acc ->
      acc
      |> State.increment_moves()
      |> maybe_consume_lamp()
    end)

    {:ok, "Time passes...", new_state}
  end

  def wait(state, _), do: wait(state, 1)

  # ============================================================
  # SCORE
  # ============================================================

  @doc "Check current score"
  def score(state) do
    rank = get_rank(state.score)

    message = """
    Your score is #{state.score} (out of a possible #{State.max_score()}).
    This gives you the rank of #{rank}.
    You have made #{state.moves} moves.
    """

    {:ok, String.trim(message), state}
  end

  defp get_rank(score) do
    cond do
      score >= 350 -> "Master Adventurer"
      score >= 330 -> "Wizard"
      score >= 300 -> "Master"
      score >= 200 -> "Adventurer"
      score >= 100 -> "Junior Adventurer"
      score >= 50 -> "Novice Adventurer"
      score >= 25 -> "Amateur Adventurer"
      true -> "Beginner"
    end
  end

  # ============================================================
  # HELPERS
  # ============================================================

  defp lit?(state, room) do
    # Room is naturally lit
    Room.lit?(room) or has_active_light_source?(state)
  end

  defp has_active_light_source?(state) do
    Enum.any?(state.inventory, fn obj_id ->
      obj = Objects.get(obj_id)
      Object.light_source?(obj) and Object.on?(obj, state)
    end)
  end

  defp maybe_consume_lamp(state) do
    lamp_on = Enum.member?(state.inventory, :lamp) and State.object_flag?(state, :lamp, :onbit)

    if lamp_on do
      new_state = State.consume_lamp_turn(state)

      # Check for warnings
      cond do
        new_state.lamp_turns == 50 ->
          # Would print warning here
          new_state
        new_state.lamp_turns == 0 ->
          State.clear_object_flag(new_state, :lamp, :onbit)
        true ->
          new_state
      end
    else
      state
    end
  end

  defp get_visible_objects_in_room(room_id, state) do
    room = Rooms.get(room_id)
    room_default_objects = MapSet.new(room.objects)

    # Get objects whose current location is this room
    # Exclude objects that are part of the room's default setup (mentioned in description)
    Objects.all_object_ids()
    |> Enum.map(&Objects.get/1)
    |> Enum.filter(fn obj ->
      location = State.get_object_location(state, obj.id) || obj.initial_location
      is_visible = location == room_id and not MapSet.member?(obj.flags, :invisiblebit)
      is_moved = State.get_object_location(state, obj.id) != nil
      # Show if visible AND (was moved here OR not a default room object)
      is_visible and (is_moved or not MapSet.member?(room_default_objects, obj.id))
    end)
  end

  defp get_container_contents(container_id, state) do
    Objects.all_object_ids()
    |> Enum.map(&Objects.get/1)
    |> Enum.filter(fn obj ->
      location = State.get_object_location(state, obj.id) || obj.initial_location
      location == container_id
    end)
  end

  defp find_object_here(name, state) do
    room_id = state.player_location
    name_lower = String.downcase(name)

    # Get all objects in room
    room_objects = Objects.all_object_ids()
                   |> Enum.map(&Objects.get/1)
                   |> Enum.filter(fn obj ->
                     location = State.get_object_location(state, obj.id) || obj.initial_location
                     location == room_id
                   end)

    # Also get objects in open containers in room
    container_contents = room_objects
                         |> Enum.filter(&Object.container?/1)
                         |> Enum.filter(&Object.open?(&1, state))
                         |> Enum.flat_map(&get_container_contents(&1.id, state))

    all_accessible = room_objects ++ container_contents

    object = Enum.find(all_accessible, &Object.matches_name?(&1, name_lower))

    if object do
      {:ok, object}
    else
      {:error, "Not found"}
    end
  end

  defp find_in_inventory(name, state) do
    name_lower = String.downcase(name)

    object = state.inventory
             |> Enum.map(&Objects.get/1)
             |> Enum.find(&Object.matches_name?(&1, name_lower))

    if object do
      {:ok, object}
    else
      {:error, "Not in inventory"}
    end
  end

  defp find_object_accessible(name, state) do
    # Search inventory first, then room
    case find_in_inventory(name, state) do
      {:ok, obj} -> {:ok, obj}
      {:error, _} -> find_object_here(name, state)
    end
  end
end

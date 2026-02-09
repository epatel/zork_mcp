defmodule ZorkMcp.Mcp.Session do
  @moduledoc """
  GenServer managing a single MCP session with game state.
  """
  use GenServer

  alias ZorkMcp.Game.State
  alias ZorkMcp.Mcp.{JsonRpc, Tools}

  # Client API

  def start_link(session_id) do
    GenServer.start_link(__MODULE__, session_id, name: via_tuple(session_id))
  end

  def process_message(session_id, message) do
    GenServer.call(via_tuple(session_id), {:process, message})
  end

  def get_game_state(session_id) do
    GenServer.call(via_tuple(session_id), :get_game_state)
  end

  defp via_tuple(session_id) do
    {:via, Registry, {ZorkMcp.SessionRegistry, session_id}}
  end

  # Server Callbacks

  @impl true
  def init(session_id) do
    state = %{
      session_id: session_id,
      initialized: false,
      protocol_version: nil,
      game_state: State.new()
    }
    {:ok, state}
  end

  @impl true
  def handle_call({:process, message}, _from, state) do
    {response, new_state} = route_message(message, state)
    {:reply, {:ok, response}, new_state}
  end

  @impl true
  def handle_call(:get_game_state, _from, state) do
    {:reply, state.game_state, state}
  end

  # Message routing

  defp route_message(%{"method" => "initialize", "id" => id, "params" => params}, state) do
    handle_initialize(id, params, state)
  end

  defp route_message(%{"method" => "notifications/initialized"}, state) do
    {:accepted, %{state | initialized: true}}
  end

  defp route_message(%{"method" => "tools/list", "id" => id}, state) do
    handle_tools_list(id, state)
  end

  defp route_message(%{"method" => "tools/call", "id" => id, "params" => params}, state) do
    handle_tools_call(id, params, state)
  end

  defp route_message(%{"method" => "ping", "id" => id}, state) do
    {JsonRpc.response(id, %{}), state}
  end

  defp route_message(%{"method" => method, "id" => id}, state) do
    {JsonRpc.error_response(id, JsonRpc.method_not_found(), "Method not found: #{method}"), state}
  end

  defp route_message(_message, state) do
    {:accepted, state}
  end

  # Handler implementations

  defp handle_initialize(id, _params, state) do
    response = JsonRpc.response(id, %{
      "protocolVersion" => "2025-11-25",
      "capabilities" => %{
        "tools" => %{
          "listChanged" => false
        }
      },
      "serverInfo" => %{
        "name" => "zork-mcp",
        "version" => "0.1.0"
      },
      "instructions" => """
      Welcome to Zork MCP! You are about to play Zork I: The Great Underground Empire.

      Use the available tools to explore the world:
      - 'look' to see your surroundings
      - 'move' with a direction (north, south, east, west, up, down) to travel
      - 'take' and 'drop' to manage your inventory
      - 'examine' to inspect objects
      - 'open', 'close', 'read' for object interactions
      - 'turn_on', 'turn_off' for devices like the lamp
      - 'inventory' to see what you're carrying
      - 'score' to check your progress

      Your goal is to collect treasures and store them in the trophy case.
      Beware of the dangers lurking in the Great Underground Empire!
      """
    })

    new_state = %{state | protocol_version: "2025-11-25"}
    {response, new_state}
  end

  defp handle_tools_list(id, state) do
    tools = Tools.list_tools()
    response = JsonRpc.response(id, %{"tools" => tools})
    {response, state}
  end

  defp handle_tools_call(id, %{"name" => name, "arguments" => arguments}, state) do
    case Tools.call_tool(name, arguments || %{}, state.game_state) do
      {:ok, result, new_game_state} ->
        response = JsonRpc.response(id, %{
          "content" => [
            %{"type" => "text", "text" => result}
          ],
          "isError" => false
        })
        {response, %{state | game_state: new_game_state}}

      {:error, message} ->
        response = JsonRpc.response(id, %{
          "content" => [
            %{"type" => "text", "text" => message}
          ],
          "isError" => true
        })
        {response, state}
    end
  end

  defp handle_tools_call(id, _params, state) do
    response = JsonRpc.error_response(id, JsonRpc.invalid_params(), "Missing name or arguments")
    {response, state}
  end
end

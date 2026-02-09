defmodule ZorkMcp.Application do
  @moduledoc """
  OTP Application for Zork MCP Server.

  Supervision tree:
  - Registry for session lookup
  - DynamicSupervisor for session processes
  - Bandit HTTP server
  """
  use Application

  @impl true
  def start(_type, _args) do
    port = Application.get_env(:zork_mcp, :port, 4000)

    children = [
      # Process registry for session lookup by ID
      {Registry, keys: :unique, name: ZorkMcp.SessionRegistry},

      # Dynamic supervisor for game sessions
      {DynamicSupervisor,
       strategy: :one_for_one,
       name: ZorkMcp.SessionSupervisor},

      # HTTP server
      {Bandit,
       plug: ZorkMcp.Mcp.Router,
       port: port}
    ]

    opts = [strategy: :one_for_one, name: ZorkMcp.Supervisor]

    case Supervisor.start_link(children, opts) do
      {:ok, pid} ->
        IO.puts("Zork MCP Server started on http://localhost:#{port}/mcp")
        {:ok, pid}

      error ->
        error
    end
  end
end

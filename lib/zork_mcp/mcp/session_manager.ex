defmodule ZorkMcp.Mcp.SessionManager do
  @moduledoc """
  Manages MCP session lifecycle.
  """

  alias ZorkMcp.Mcp.Session

  @doc "Get or create a session based on request"
  def get_or_create_session(conn, message) do
    case get_session_id(conn) do
      nil ->
        # Only create session on initialize request
        if message["method"] == "initialize" do
          create_session()
        else
          {:error, :session_required}
        end

      session_id ->
        if session_exists?(session_id) do
          {:ok, session_id}
        else
          {:error, :session_not_found}
        end
    end
  end

  @doc "Create a new session"
  def create_session do
    session_id = generate_session_id()

    case DynamicSupervisor.start_child(
      ZorkMcp.SessionSupervisor,
      {Session, session_id}
    ) do
      {:ok, _pid} -> {:ok, session_id}
      {:error, reason} -> {:error, reason}
    end
  end

  @doc "Terminate a session"
  def terminate_session(session_id) do
    case Registry.lookup(ZorkMcp.SessionRegistry, session_id) do
      [{pid, _}] ->
        DynamicSupervisor.terminate_child(ZorkMcp.SessionSupervisor, pid)
        :ok
      [] ->
        {:error, :not_found}
    end
  end

  @doc "Check if session exists"
  def session_exists?(session_id) do
    case Registry.lookup(ZorkMcp.SessionRegistry, session_id) do
      [{_pid, _}] -> true
      [] -> false
    end
  end

  defp generate_session_id do
    :crypto.strong_rand_bytes(32)
    |> Base.url_encode64(padding: false)
  end

  defp get_session_id(conn) do
    case Plug.Conn.get_req_header(conn, "mcp-session-id") do
      [session_id] -> session_id
      _ -> nil
    end
  end
end

defmodule ZorkMcp.Mcp.Router do
  @moduledoc """
  HTTP router for MCP Streamable HTTP transport.

  Supports:
  - POST /mcp - Handle JSON-RPC requests
  - GET /mcp - SSE streaming with keep-alive heartbeat
  - DELETE /mcp - Terminate session
  """
  use Plug.Router

  alias ZorkMcp.Mcp.{Session, SessionManager, JsonRpc}

  plug Plug.Logger
  plug :match
  plug Plug.Parsers,
    parsers: [:json],
    json_decoder: Jason
  plug :dispatch

  # Health check
  get "/" do
    send_resp(conn, 200, "Zork MCP Server")
  end

  # MCP endpoint - POST for requests
  post "/mcp" do
    message = conn.body_params

    case SessionManager.get_or_create_session(conn, message) do
      {:ok, session_id} ->
        case Session.process_message(session_id, message) do
          {:ok, :accepted} ->
            conn
            |> put_resp_header("mcp-session-id", session_id)
            |> send_resp(202, "")

          {:ok, response} ->
            conn
            |> put_resp_header("mcp-session-id", session_id)
            |> put_resp_content_type("application/json")
            |> send_resp(200, Jason.encode!(response))
        end

      {:error, :session_required} ->
        error = JsonRpc.error_response(
          message["id"],
          -32600,
          "Session required. Send initialize request first."
        )
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(400, Jason.encode!(error))

      {:error, :session_not_found} ->
        error = JsonRpc.error_response(
          message["id"],
          -32600,
          "Session not found or expired."
        )
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(404, Jason.encode!(error))

      {:error, reason} ->
        error = JsonRpc.error_response(
          message["id"],
          JsonRpc.internal_error(),
          "Internal error: #{inspect(reason)}"
        )
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(500, Jason.encode!(error))
    end
  end

  # MCP endpoint - GET for SSE streaming with keep-alive
  get "/mcp" do
    session_id = get_session_id(conn)

    if session_id && SessionManager.session_exists?(session_id) do
      # Monitor the session so we close the stream if it terminates
      [{session_pid, _}] = Registry.lookup(ZorkMcp.SessionRegistry, session_id)
      ref = Process.monitor(session_pid)

      conn =
        conn
        |> put_resp_header("mcp-session-id", session_id)
        |> put_resp_content_type("text/event-stream")
        |> put_resp_header("cache-control", "no-cache")
        |> put_resp_header("connection", "keep-alive")
        |> send_chunked(200)

      case send_sse_event(conn, "connected", %{"status" => "ok"}) do
        {:ok, conn} -> sse_keepalive_loop(conn, ref)
        {:error, _} -> conn
      end
    else
      send_resp(conn, 400, "Session ID required")
    end
  end

  # MCP endpoint - DELETE to terminate session
  delete "/mcp" do
    case get_session_id(conn) do
      nil ->
        send_resp(conn, 400, "Session ID required")

      session_id ->
        case SessionManager.terminate_session(session_id) do
          :ok -> send_resp(conn, 204, "")
          {:error, :not_found} -> send_resp(conn, 404, "Session not found")
        end
    end
  end

  match _ do
    send_resp(conn, 404, "Not Found")
  end

  # SSE keep-alive loop - sends periodic heartbeat comments to prevent disconnect
  defp sse_keepalive_loop(conn, session_ref) do
    keepalive_ms = Application.get_env(:zork_mcp, :sse_keepalive_interval_ms, 30_000)

    receive do
      {:DOWN, ^session_ref, :process, _, _} ->
        # Session terminated, close the SSE stream
        conn
    after
      keepalive_ms ->
        case chunk(conn, ": keepalive\n\n") do
          {:ok, conn} -> sse_keepalive_loop(conn, session_ref)
          {:error, _} -> conn
        end
    end
  end

  # Helpers

  defp get_session_id(conn) do
    case get_req_header(conn, "mcp-session-id") do
      [session_id] -> session_id
      _ -> nil
    end
  end

  defp send_sse_event(conn, event, data) do
    message = "event: #{event}\ndata: #{Jason.encode!(data)}\n\n"
    chunk(conn, message)
  end
end

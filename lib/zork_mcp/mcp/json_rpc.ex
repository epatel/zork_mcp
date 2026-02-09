defmodule ZorkMcp.Mcp.JsonRpc do
  @moduledoc """
  JSON-RPC 2.0 message helpers for MCP protocol.
  """

  @doc "Create a JSON-RPC request"
  @spec request(integer(), String.t(), map()) :: map()
  def request(id, method, params \\ %{}) do
    %{
      "jsonrpc" => "2.0",
      "id" => id,
      "method" => method,
      "params" => params
    }
  end

  @doc "Create a JSON-RPC response"
  @spec response(integer() | nil, map()) :: map()
  def response(id, result) do
    %{
      "jsonrpc" => "2.0",
      "id" => id,
      "result" => result
    }
  end

  @doc "Create a JSON-RPC error response"
  @spec error_response(integer() | nil, integer(), String.t(), map() | nil) :: map()
  def error_response(id, code, message, data \\ nil) do
    error = %{"code" => code, "message" => message}
    error = if data, do: Map.put(error, "data", data), else: error

    %{
      "jsonrpc" => "2.0",
      "id" => id,
      "error" => error
    }
  end

  @doc "Create a JSON-RPC notification (no id)"
  @spec notification(String.t(), map()) :: map()
  def notification(method, params \\ %{}) do
    %{
      "jsonrpc" => "2.0",
      "method" => method,
      "params" => params
    }
  end

  # Standard JSON-RPC error codes
  def parse_error, do: -32700
  def invalid_request, do: -32600
  def method_not_found, do: -32601
  def invalid_params, do: -32602
  def internal_error, do: -32603
end

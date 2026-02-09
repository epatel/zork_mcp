defmodule ZorkMcp.Mcp.Tools do
  @moduledoc """
  MCP tool definitions for Zork game actions.
  """

  alias ZorkMcp.Game.Engine

  @tools [
    %{
      "name" => "look",
      "description" => "Look around the current room to see its description, exits, and visible objects.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{},
        "additionalProperties" => false
      }
    },
    %{
      "name" => "move",
      "description" => "Move in a direction. Valid: north/n, south/s, east/e, west/w, up/u, down/d, northeast/ne, northwest/nw, southeast/se, southwest/sw, in, out.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "direction" => %{
            "type" => "string",
            "description" => "The direction to move"
          }
        },
        "required" => ["direction"]
      }
    },
    %{
      "name" => "take",
      "description" => "Pick up an object and add it to your inventory.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The name of the object to pick up"
          }
        },
        "required" => ["object"]
      }
    },
    %{
      "name" => "drop",
      "description" => "Drop an object from your inventory into the current room.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The name of the object to drop"
          }
        },
        "required" => ["object"]
      }
    },
    %{
      "name" => "inventory",
      "description" => "List all objects you are currently carrying.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{},
        "additionalProperties" => false
      }
    },
    %{
      "name" => "examine",
      "description" => "Examine an object closely to get a detailed description.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The name of the object to examine"
          }
        },
        "required" => ["object"]
      }
    },
    %{
      "name" => "open",
      "description" => "Open a container, door, or other openable object.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The name of the object to open"
          }
        },
        "required" => ["object"]
      }
    },
    %{
      "name" => "close",
      "description" => "Close a container, door, or other closeable object.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The name of the object to close"
          }
        },
        "required" => ["object"]
      }
    },
    %{
      "name" => "read",
      "description" => "Read text on an object (signs, books, leaflets, etc.).",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The name of the object to read"
          }
        },
        "required" => ["object"]
      }
    },
    %{
      "name" => "put",
      "description" => "Put an object into or onto another object (container or surface).",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The object to place"
          },
          "target" => %{
            "type" => "string",
            "description" => "The container or surface"
          }
        },
        "required" => ["object", "target"]
      }
    },
    %{
      "name" => "turn_on",
      "description" => "Turn on a device or light source (like a lamp).",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The object to turn on"
          }
        },
        "required" => ["object"]
      }
    },
    %{
      "name" => "turn_off",
      "description" => "Turn off a device or light source.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "object" => %{
            "type" => "string",
            "description" => "The object to turn off"
          }
        },
        "required" => ["object"]
      }
    },
    %{
      "name" => "attack",
      "description" => "Attack an enemy with a weapon.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "target" => %{
            "type" => "string",
            "description" => "The creature to attack"
          },
          "weapon" => %{
            "type" => "string",
            "description" => "The weapon to use (optional)"
          }
        },
        "required" => ["target"]
      }
    },
    %{
      "name" => "wait",
      "description" => "Wait and let time pass.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{
          "turns" => %{
            "type" => "integer",
            "description" => "Number of turns to wait (default: 1)",
            "minimum" => 1,
            "maximum" => 10
          }
        }
      }
    },
    %{
      "name" => "score",
      "description" => "Check your current score and ranking.",
      "inputSchema" => %{
        "type" => "object",
        "properties" => %{},
        "additionalProperties" => false
      }
    }
  ]

  @doc "Get all tool definitions"
  def list_tools, do: @tools

  @doc "Execute a tool by name with arguments"
  def call_tool(name, arguments, game_state) do
    case name do
      "look" -> Engine.look(game_state)
      "move" -> Engine.move(game_state, arguments["direction"])
      "take" -> Engine.take(game_state, arguments["object"])
      "drop" -> Engine.drop(game_state, arguments["object"])
      "inventory" -> Engine.inventory(game_state)
      "examine" -> Engine.examine(game_state, arguments["object"])
      "open" -> Engine.open(game_state, arguments["object"])
      "close" -> Engine.close(game_state, arguments["object"])
      "read" -> Engine.read(game_state, arguments["object"])
      "put" -> Engine.put(game_state, arguments["object"], arguments["target"])
      "turn_on" -> Engine.turn_on(game_state, arguments["object"])
      "turn_off" -> Engine.turn_off(game_state, arguments["object"])
      "attack" -> Engine.attack(game_state, arguments["target"], arguments["weapon"])
      "wait" -> Engine.wait(game_state, Map.get(arguments, "turns", 1))
      "score" -> Engine.score(game_state)
      _ -> {:error, "Unknown tool: #{name}"}
    end
  end
end

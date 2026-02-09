# Zork MCP Server

An MCP (Model Context Protocol) server that implements the world of Zork I: The Great Underground Empire. Play the classic text adventure through any MCP-compatible client like Claude Desktop.

## Overview

This server exposes Zork gameplay through MCP tools via the Streamable HTTP transport. Built in Elixir using Bandit for HTTP serving and GenServer for session state management.

## Requirements

- Elixir 1.15+
- Erlang/OTP 26+

## Installation

```bash
cd /path/to/zork_mcp
mix deps.get
mix compile
```

## Running

### Direct
```bash
mix run --no-halt
```

### Via Screen (recommended)
```bash
screen -dmS zork /path/to/zork_mcp/start.sh
```

### Check Status
```bash
screen -ls          # List screen sessions
screen -r zork      # Attach to session
curl http://localhost:4000/  # Test server
```

## Endpoints

| Endpoint | Description |
|----------|-------------|
| `http://localhost:4000/` | Health check |
| `http://localhost:4000/mcp` | MCP protocol endpoint |

## Claude Desktop Configuration

Add to your Claude Desktop MCP configuration:

```json
{
  "mcpServers": {
    "zork": {
      "url": "https://your-server.example.com/zork-mcp/mcp",
      "transport": "streamable-http"
    }
  }
}
```

## MCP Tools

| Tool | Description | Parameters |
|------|-------------|------------|
| `look` | Describe current room and visible objects | - |
| `move` | Move in a direction | `direction`: n/s/e/w/u/d/ne/nw/se/sw/in/out |
| `take` | Pick up an object | `object`: name of object |
| `drop` | Drop an object | `object`: name of object |
| `inventory` | List carried items | - |
| `examine` | Inspect an object closely | `object`: name of object |
| `open` | Open a container or door | `object`: name of object |
| `close` | Close a container or door | `object`: name of object |
| `read` | Read text on an object | `object`: name of object |
| `put` | Put object in/on container | `object`, `target` |
| `turn_on` | Turn on a light source | `object`: name of object |
| `turn_off` | Turn off a light source | `object`: name of object |
| `attack` | Attack an enemy | `target`, `weapon` (optional) |
| `wait` | Let time pass | `turns` (optional, default: 1) |
| `score` | Check current score | - |

## Game World

Implements a subset of Zork I including:

**Above Ground**
- West of House (starting location)
- North/South/Behind House
- Forest areas
- Clearing and forest path

**Inside the House**
- Kitchen
- Living Room (with trophy case)
- Attic

**Underground**
- Cellar
- Troll Room
- Maze
- Dam and Reservoir areas
- Gallery and Studio
- Temple and Altar

**Notable Objects**
- Brass lantern (light source, limited fuel)
- Elvish sword (glows near enemies)
- Mailbox with leaflet
- Trophy case (deposit treasures for points)
- Various treasures: jeweled egg, painting, platinum bar, etc.

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                   HTTP (Bandit)                      │
│                        │                             │
│              ┌─────────┴─────────┐                  │
│              │   MCP Router      │                  │
│              │   (Plug.Router)   │                  │
│              └─────────┬─────────┘                  │
│                        │                             │
│    ┌───────────────────┼───────────────────┐        │
│    │           Session Manager             │        │
│    │      (Registry + DynamicSupervisor)   │        │
│    └───────────────────┬───────────────────┘        │
│                        │                             │
│         ┌──────────────┼──────────────┐             │
│         │         │         │         │             │
│      Session   Session   Session   Session          │
│     (GenServer) ...                                 │
│         │                                           │
│    ┌────┴────┐                                      │
│    │  Game   │                                      │
│    │ Engine  │                                      │
│    └────┬────┘                                      │
│         │                                           │
│    ┌────┴────┐                                      │
│    │  World  │                                      │
│    │ (Rooms, │                                      │
│    │ Objects)│                                      │
│    └─────────┘                                      │
└─────────────────────────────────────────────────────┘
```

## Project Structure

```
zork_mcp/
├── mix.exs                 # Dependencies
├── config/config.exs       # Configuration
├── start.sh                # Screen startup script
├── lib/zork_mcp/
│   ├── application.ex      # OTP Application
│   ├── mcp/
│   │   ├── router.ex       # HTTP routing
│   │   ├── session.ex      # Session GenServer
│   │   ├── session_manager.ex
│   │   ├── json_rpc.ex     # JSON-RPC 2.0
│   │   └── tools.ex        # MCP tool definitions
│   ├── game/
│   │   ├── state.ex        # Game state struct
│   │   └── engine.ex       # Game logic
│   └── world/
│       ├── room.ex         # Room struct
│       ├── object.ex       # Object struct
│       ├── rooms.ex        # Room definitions
│       └── objects.ex      # Object definitions
└── nginx-zork-mcp.conf     # nginx proxy config
```

## Testing with curl

```bash
# Initialize session
curl -X POST http://localhost:4000/mcp \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}'

# Note the Mcp-Session-Id header in response

# Call a tool (use session ID from above)
curl -X POST http://localhost:4000/mcp \
  -H 'Content-Type: application/json' \
  -H 'Mcp-Session-Id: YOUR_SESSION_ID' \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"look","arguments":{}}}'
```

## Credits

- Original Zork by Infocom (1980)
- ZIL source: https://github.com/historicalsource/zork1
- MCP Protocol: https://modelcontextprotocol.io

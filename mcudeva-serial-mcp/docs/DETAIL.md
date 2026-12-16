# GD32 MCUDeva serial port

Connects the `serial-mcp` MCP server that ships with the GigaDevice GD32 DevSuite VS Code extension. It gives the agent one `serial-port` tool for MCU USART work: discover ports, then send bytes to a port and read the reply.

## What it registers

The connection is a local `stdio` process started through the bundle's own `launch.cmd`:

- command: `C:\Windows\System32\cmd.exe` with `/d /c <profile>\node_modules\@local\mcudeva-serial-mcp\launch.cmd serial-mcp`; the patch resolves that path at activation from the profile base URL, so the repository can be cloned anywhere
- discovery: `launch.cmd` takes the newest `gigadevicesemiconductor.gd32-devsuite-vscode-*` folder (by folder timestamp) under `%USERPROFILE%\.vscode\extensions`, falling back to `%USERPROFILE%\.vscode-insiders\extensions` and `%USERPROFILE%\.cursor\extensions`, and runs `<extension>\mcudeva\mcudeva.exe serial-mcp` with that `mcudeva` folder as the working directory
- override: set `MCUDEVA_EXE_OVERRIDE` to a full `mcudeva.exe` path when the extension lives somewhere unusual

Once connected, the tool appears as `serial-port`. It takes `action` plus the usual port parameters — `port`, `baudRate`, `dataBits`, `stopBits`, `parity`, `data`, `timeoutMs`, `encoding` — and a `keepLogFile` switch.

## Usage

- `action=list` discovers the serial ports the server can see.
- `action=transact` sends bytes and reads the reply in one call, keeping the port open between send and receive — the practical choice for a request/response USART check.

Defaults come from the global MCUDeva configuration at `%USERPROFILE%\.mcudeva\config.json`, so a port configured there needs only the action and data.

## Requirements and limits

- The launcher discovers the extension on every start, so upgrading DevSuite to a new versioned folder keeps working without editing this bundle. When no extension is found the server stays disconnected and the Host log records the launcher message — set `MCUDEVA_EXE_OVERRIDE` to point at `mcudeva.exe` directly.
- A port can be held by only one process. Close other terminals, or another agent session, that already opened the same port before transacting.
- The server does not create or share the port with the DSH process; it opens the port itself for the duration of a call.
- The tool schema enters every request while the connection is active, which costs prompt tokens even when no serial work is done. Disable this bundle on machines without a serial port.
- `cordis.patch.yml` is read when the bundle is applied: after editing it, toggle the bundle off and on in the Plugins panel (or restart the Host) so the new patch loads. No repository path is hard-coded in that patch — only the installed package name `@local/mcudeva-serial-mcp` is referenced.

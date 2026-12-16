# GD32 MCUDeva tools

Connects the `mcudeva` MCP server that ships with the GigaDevice GD32 DevSuite VS Code extension, so the agent can drive the GD32 toolchain directly: probe discovery, CMake project setup, firmware build, chip erase/reset, download and GDB debugging.

## What it registers

The connection is a local `stdio` process started through the bundle's own `launch.cmd`:

- command: `C:\Windows\System32\cmd.exe` with `/d /c <profile>\node_modules\@local\mcudeva-mcp\launch.cmd mcp`; the patch resolves that path at activation from the profile base URL, so the repository can be cloned anywhere
- discovery: `launch.cmd` takes the newest `gigadevicesemiconductor.gd32-devsuite-vscode-*` folder (by folder timestamp) under `%USERPROFILE%\.vscode\extensions`, falling back to `%USERPROFILE%\.vscode-insiders\extensions` and `%USERPROFILE%\.cursor\extensions`, and runs `<extension>\mcudeva\mcudeva.exe mcp` with that `mcudeva` folder as the working directory
- override: set `MCUDEVA_EXE_OVERRIDE` to a full `mcudeva.exe` path when the extension lives somewhere unusual

Once connected, tools appear under the `mcudeva` namespace:

| Tool | Purpose |
|---|---|
| `probe-scan` | Detect connected probes (GD-Link, J-Link, OpenOCD) |
| `project-pull` / `project-sync` | Create or refresh a GD32 MCU project |
| `cmake-init` / `cmake-build` | Configure and build with CMake + Ninja |
| `chip-erase` / `chip-reset` | Erase or reset the target chip |
| `firmware-download` | Flash a built firmware image |
| `gdb-debug` | Start and drive a GDB debug session |
| `peripheral-query` | Read peripheral information from the chip SVD |

## Usage

Ask for a GD32 task in plain language, for example "scan for my GD32 probe", "build the Debug preset of this project", or "flash `build/Debug/app.elf` and check that it starts".

## Requirements and limits

- The launcher discovers the extension on every start, so upgrading DevSuite to a new versioned folder keeps working without editing this bundle. When no extension is found the server stays disconnected and the Host log records the launcher message — set `MCUDEVA_EXE_OVERRIDE` to point at `mcudeva.exe` directly.
- `mcudeva.exe` is a self-contained Node binary, so the first connection can take a few seconds; startup allows 60 seconds.
- Destructive actions such as erase and download require explicit confirmation arguments; the server rejects calls that omit them.
- Probe and chip operations need the debug probe to be connected and visible to the server's own probe scan.
- All ten tool schemas enter every request while the connection is active, which costs prompt tokens even when no GD32 tool is used. Disable this bundle when working on unrelated projects.
- `cordis.patch.yml` is read when the bundle is applied: after editing it, toggle the bundle off and on in the Plugins panel (or restart the Host) so the new patch loads. No repository path is hard-coded in that patch — only the installed package name `@local/mcudeva-mcp` is referenced.

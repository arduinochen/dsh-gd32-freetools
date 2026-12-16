# dsh-gd32-freetools

面向 [DeepSeek Harness](https://github.com/deepseek-ai)（DSH）的两个插件（bundle），把 VS Code 的 **GD32 DevSuite** 扩展自带的 `mcudeva` MCP 服务接入 DSH，让 Agent 可以直接编译、烧录、调试 GD32 固件并抓取串口输出。

| 插件 | 目录 | 接入的 MCP | 工具 |
| --- | --- | --- | --- |
| GD32 MCUDeva 工具 | `mcudeva-mcp/` | `mcudeva.exe mcp` | 10 个：`chip-erase` `chip-reset` `cmake-build` `cmake-init` `firmware-download` `gdb-debug` `peripheral-query` `project-pull` `project-sync` `probe-scan` |
| GD32 MCUDeva 串口 | `mcudeva-serial-mcp/` | `mcudeva.exe serial-mcp` | 1 个：`serial-port`（列串口、收发、后台抓取/读取） |

两个插件彼此独立、可以单独启停，都只依赖 DSH 自带的 `@deepseek-ai/dsh-mcp-client`。

## 工作原理

- 每个插件是一个配置型 bundle：`cordis.patch.yml` 插入一条 `@deepseek-ai/dsh-mcp-client` 的 stdio 连接。
- 实际启动链：`cmd.exe /d /c <DSH profile>\node_modules\@local\mcudeva-mcp\launch.cmd mcp`（串口插件为 `launch.cmd serial-mcp`）。
- `launch.cmd` 每次启动时查找**最新版本**的 `gigadevicesemiconductor.gd32-devsuite-vscode-*` 扩展目录（按目录时间倒序）：先找 `%USERPROFILE%\.vscode\extensions`，再兜底 `.vscode-insiders\extensions`、`.cursor\extensions`，然后运行其中的 `mcudeva\mcudeva.exe` 并把工作目录切到 `mcudeva`。DevSuite 升级换了版本目录不需要改配置。
- 如果扩展装在别处，设置环境变量 `MCUDEVA_EXE_OVERRIDE` 指向 `mcudeva.exe` 的完整路径即可。
- `cordis.patch.yml` 里 `launch.cmd` 的路径不是写死的：配置值用 `!!js` 在激活时根据 DSH profile 的 base URL 拼出 `node_modules/@local/<包名>/launch.cmd`，所以仓库可以 clone 到任意目录。

## 前置条件

- Windows（启动脚本是 `.cmd`，`mcudeva.exe` 也是 Windows 版）
- VS Code（或 Cursor）已装 **GD32 DevSuite** 扩展 `gigadevicesemiconductor.gd32-devsuite-vscode`，扩展目录下有 `mcudeva\mcudeva.exe`
- 在扩展里用 **GD32: Toolchain Configuration** 配好工具路径（保存在 `%USERPROFILE%\.mcudeva\config.json`），编译/烧录/调试工具才可用
- DeepSeek Harness

## 安装

1. 克隆仓库到任意目录：

   ```powershell
   git clone https://github.com/arduinochen/dsh-gd32-freetools.git
   ```

2. 在 DSH 的 Plugins 面板用 **Add plugin**（本地目录）分别添加 `mcudeva-mcp` 和 `mcudeva-serial-mcp` 两个子目录；或者让 Agent 调用 `install_bundle`，target 填这两个子目录的绝对路径。

3. 确认两个 bundle 已启用。连接成功后工具会以 `mcp__mcudeva__*` 与 `mcp__mcudeva-serial__*` 出现。

## 使用示例

- “查一下 GD32F470VIT6 有哪些外设”——`peripheral-query` / `listPeripherals`
- “编译 my-gd32-project 的 Debug 配置”——`cmake-build`
- “先开始抓 COM3，再复位板子，然后把启动日志读出来”——`serial-port action=startCapture` → `gdb-debug action=reset` → `serial-port action=readCapture`

## 已知限制

- `cordis.patch.yml` 只在该 bundle 被应用时读取：修改后需要在 Plugins 面板把 bundle 关一次再开（或重启 Host）。
- mcudeva 的 10 个工具 schema 在连接期间会进入每个请求的上下文，占 token；不调 MCU 时建议把 bundle 禁用。
- mcudeva 的探针类工具（`probe-scan` / `chip-erase` / `firmware-download` / `gdb-debug`）的 `probe` / `serverType` 只支持 `jlink`、`openocd`、`gdlink`。用 CMSIS-DAP（如 mbed DAPLink）时走 `openocd` + 工程的 OpenOCD 配置；已用 DAPLink + openocd 验证过烧录。
- `firmware-download` 优先吃 `.hex`；`.elf` 对 GD-Link 不适用，`.bin` 需要另给 `address`。
- 插件只做了 Windows 支持；其他系统需要另写启动器。

## 目录结构

```
mcudeva-mcp/
  package.json         # bundle manifest（dsh.bundle.patch）
  cordis.patch.yml     # 插入 @deepseek-ai/dsh-mcp-client
  launch.cmd           # 自动定位 mcudeva.exe 并启动 mcp 子命令
  locale/en.json       # 插件面板标题/描述
  locale/zh.json
  docs/DETAIL.md       # 插件详情页
  icon.svg
mcudeva-serial-mcp/    # 同上，对应 serial-mcp 子命令
```

## License

MIT，见 [LICENSE](LICENSE)。

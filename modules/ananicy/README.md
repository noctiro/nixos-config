# Ananicy 进程规则

这份清单覆盖 NBook 桌面配置和开发 shell。`rules/` 先定义策略，再按桌面、应用、网络、开发、游戏、工具分组；每组按进程名排序。

| 策略 | 用途 |
| --- | --- |
| `Interactive` | 终端、编辑器和桌面应用：`nice -2`。 |
| `Audio` | PipeWire 和 WirePlumber：`nice -4`，不切换实时调度策略。 |
| `BackgroundTransfer` | qBittorrent：`nice 8`，降低 I/O 优先级，不使用 `SCHED_IDLE`。 |
| `Build` | 已明确识别的编译、链接进程：`nice 5`。 |
| `Default` | 收录进程名，但不修改优先级。用于 SSH、网络服务、通用运行时和交互式命令行工具。 |

规则匹配进程名，不匹配 Nix 包名。一个包可能有多个程序，也可能只有包装脚本；例如 `pciutils` 收录为 `lspci`，LocalSend 收录为 `localsend_app`。不要给所有 `electron`、`java` 或 `python3` 进程套用某个应用的优先级；如果包装器无法区分具体应用，应保留系统默认。字体、库、Shell 补全和 GNOME 扩展不单独匹配。

增删软件时，检查对应分组是否需要更新。应用后使用 `ananicy-cpp dump rules` 检查生效规则；进程名有疑问时用包的可执行文件和运行中的进程交叉确认。这里只管理调度规则，不安装或卸载软件。

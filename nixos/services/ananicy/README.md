# Ananicy 进程规则

Ananicy 按进程名应用 CPU 和 I/O 调度策略。优先级的数值集中在[策略文件](rules/00-policies.types)。

| 策略 | 进程示例 | 调度设置 |
| --- | --- | --- |
| `Interactive` | Kitty、Zed、GNOME Shell | nice 值 `-2` |
| `Audio` | PipeWire、WirePlumber | nice 值 `-4` |
| `BackgroundTransfer` | qBittorrent | nice 值 8，I/O 类别为 `best-effort`，优先级为 6 |
| `Build` | `cc1`、`ld.lld`、`rustc` | nice 值 5 |
| `Default` | SSH、网络服务、通用运行时 | 保留进程原有的优先级 |

## 添加规则

用 `ps -eo comm` 查看运行中的进程名，在对应用途的 `.rules` 文件中按名称顺序加入条目。比如 `pciutils` 的查询命令写作 `lspci`，LocalSend 写作 `localsend_app`。[工具规则](rules/60-utilities.rules) · [网络规则](rules/30-network.rules)

`java` 和 `python3` 可以运行多种程序，这类共享进程名使用 `Default`。切换系统配置后，运行 `ananicy-cpp dump rules` 查看规则。

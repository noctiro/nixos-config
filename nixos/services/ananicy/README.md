# Ananicy 进程规则

Ananicy 按进程名应用 CPU 和 I/O 调度策略。优先级的数值集中在[策略文件](rules/00-policies.types)。

| 策略 | 进程示例 | 调度设置 |
| --- | --- | --- |
| `Interactive` | Kitty、LibreWolf、Zed、GNOME Shell | nice 值 `-2` |
| `Audio` | PipeWire、WirePlumber | nice 值 `-4` |
| `BackgroundTransfer` | qBittorrent | nice 值 8，I/O 类别为 `best-effort`，优先级为 6 |
| `Build` | `cc1`、`ld.lld`、`rustc` | nice 值 5 |
| `Default` | SSH、网络服务、通用运行时 | 保留进程原有的优先级 |

## 添加规则

Ananicy 优先匹配 `/proc/<PID>/cmdline` 中 `argv[0]` 的文件名，其次尝试可执行文件名，最后使用可能被截断的 `comm`。Nixpkgs 会把 `.程序名-wrapped` 识别为 `程序名`。在对应用途的 `.rules` 文件中按名称顺序添加条目，例如 `lspci` 和 `localsend_app`。[工具规则](rules/60-utilities.rules) · [网络规则](rules/30-network.rules)

共享运行时保留原有优先级。Hermes Gateway 和 GNOME Browser Connector 的启动名是 Python 解释器。GNOME Shell 扩展的主代码在 `gnome-shell` 进程内运行，适用 Shell 的规则。

systemd 负责进程的 cgroup 归属。Ananicy 的 cgroup 迁移和实时任务迁移兼容选项均已关闭。切换系统配置后，运行 `ananicy-cpp dump rules` 查看生效规则。

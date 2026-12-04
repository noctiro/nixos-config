# 桌面调度策略

Ananicy 按进程名匹配，在 NBook 上通常取 `/proc/<PID>/cmdline` 首项的文件名。命中后将现有线程的 nice 设为规则值，短任务可能在生效前退出。同一 CPU 调度组内的普通线程竞争时，nice 越小，CPU 份额越大。跨组份额还取决于 cgroup 的层级和权重。

在对应的 `.rules` 文件中为进程选职责，统一在 `00-policies.types` 设置 nice 值。[nice 值](rules/00-policies.types) · [桌面规则](rules/10-desktop.rules) · [网络规则](rules/30-network.rules) · [开发规则](rules/40-development.rules) · [系统规则](rules/60-system.rules)

| 职责 | nice | 适用条件与实例 |
| --- | ---: | --- |
| `UserInput` | `-2` | 处理按键、输入法转换和候选反馈，如 IBus。 |
| `InteractiveService` | `-1` | 其他应用等它响应后才能继续，如 Mihomo、nsncd 和 D-Bus broker。 |
| `InteractiveHelper` | `+2` | 前台操作按需调用的辅助进程，如缩略图生成器和 `llvm-symbolizer`。 |
| `BackgroundApp` | `+3` | 同一进程在后台执行任务并提供操作界面，如图形版 qBittorrent。 |
| `BuildWorker` | `+5` | 生成源码、编译、汇编、链接和处理目标文件，如 Bison、`javac` 和 `objcopy`。 |
| `BackgroundJob` | `+8` | 后台打包、生成运行时镜像、汇集调试信息或无界面下载。 |
| `Maintenance` | `+10` | 更新可重建的缓存和索引。 |

Mihomo 的交互和批量流量共用 `InteractiveService`，配置校验 `mihomo -t` 也可能命中该规则。Mutter、PipeWire 和 WirePlumber 自行设置显示和音频线程的优先级，LocalSearch 沿用空闲调度。

`java`、Python、Electron、shell、make 和 ninja 沿用调用者或程序设置。JDK 规则匹配专用工具名，Gradle 守护进程内的 Java 编译沿用该进程的调度。

NBook 的 `nix-daemon.service` 使用 `SCHED_BATCH`，最多并行两个本地 Nix 构建，每个向构建系统请求六核。[工作站配置](../../system/workstation-performance.nix) · [NBook 构建配置](../../../hosts/personal/NBook/performance.nix)

用 `ananicy-cpp dump rules` 查看规则，`ps -L -p <PID> -o tid,cls,rtprio,ni,comm` 检查线程的实际策略，`cat /proc/<PID>/cgroup` 查看进程所在的组。

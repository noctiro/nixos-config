# 桌面调度策略

Ananicy 按进程名匹配，在 NBook 上通常取 `/proc/<PID>/cmdline` 第一项的文件名。匹配后，它把现有线程的 nice 设为绝对值。同一 CPU 调度组里的普通线程发生竞争时，nice 较小的线程得到较大份额。短任务可能在规则生效前已结束。[规则类型](rules/00-policies.types)

在对应领域的 `.rules` 文件里给进程选择职责，nice 值集中定义在 `00-policies.types`。例如同样处理网络流量，代理转发服务、图形下载客户端和无界面下载服务分别有自己的响应要求。

| 职责 | nice | 适用条件与实例 |
| --- | ---: | --- |
| `UserInput` | `-2` | 直接处理按键、输入法转换和候选反馈，例如 IBus。 |
| `InteractiveService` | `-1` | 其他应用要等它响应才能继续，例如 Mihomo 转发连接、nsncd 应答名称查询、D-Bus broker 转发消息。 |
| `InteractiveHelper` | `+2` | 前台应用按需调用的辅助进程，结果直接用于当前操作，例如生成缩略图，或用 llvm-symbolizer 将调试地址转换为函数名和源码行号。 |
| `BackgroundApp` | `+3` | 主要工作在后台持续进行，用户通过同一进程的界面查看进度或控制任务，例如图形版 qBittorrent。 |
| `BuildWorker` | `+5` | 工具链中生成源码、编译、汇编、链接和处理目标文件的进程，例如 Bison、javac 和 objcopy。 |
| `BackgroundJob` | `+8` | 可以在后台等待完成的工作，例如 CPack 和 jpackage 打包、jlink 生成运行时镜像、dwp 汇集调试信息，以及无界面下载。 |
| `Maintenance` | `+10` | 更新可重建的缓存和索引，例如字体、图标、MIME 类型、桌面文件关联和手册索引。 |

普通应用默认继承优先级。跨组的 CPU 份额还取决于 cgroup 的层级和权重，空闲时后台任务仍可使用空闲 CPU。

Mihomo 同时转发交互请求和批量流量，所以只提高一档。Ananicy 按进程名匹配，单独运行的 `mihomo -t` 配置校验也可能命中。Mutter、PipeWire 和 WirePlumber 自行设置显示与音频线程的优先级，LocalSearch 沿用空闲调度。通用的 `java`、Python、Electron、shell、make 和 ninja 保留调用者或程序自己的设置。JDK 规则只匹配以专用名称启动的工具，在 Gradle 守护进程内执行的 Java 编译沿用该守护进程的调度。[桌面规则](rules/10-desktop.rules) · [网络规则](rules/30-network.rules) · [开发规则](rules/40-development.rules) · [系统规则](rules/60-system.rules)

NBook 的 Nix 构建由系统服务 `nix-daemon.service` 承载，使用 `SCHED_BATCH`，配置为两个并行构建，每个向构建系统请求六核。[工作站配置](../../system/workstation-performance.nix) · [NBook 构建配置](../../../hosts/personal/NBook/performance.nix)

用 `ananicy-cpp dump rules` 查看规则，`ps -L -p <PID> -o tid,cls,rtprio,ni,comm` 检查线程的实际策略，`cat /proc/<PID>/cgroup` 查看进程所在的组。

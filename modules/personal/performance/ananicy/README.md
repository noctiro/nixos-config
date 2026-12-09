# Desktop Scheduling Policy

Ananicy matches processes by name (on NBook, usually the basename of `argv[0]` in `/proc/<PID>/cmdline`) and sets existing threads to the rule's nice value; short-lived tasks may exit first. Within a CPU scheduling group, lower nice gets more CPU share; across groups, cgroup hierarchy and weights also apply.

Assign roles in `.rules` files; set nice values in `00-policies.types`. [Nice values](rules/00-policies.types) · [Desktop rules](rules/10-desktop.rules) · [Network rules](rules/30-network.rules) · [Development rules](rules/40-development.rules) · [System rules](rules/60-system.rules)

| Role | nice | Criteria & Examples |
| --- | ---: | --- |
| `UserInput` | `-2` | Keystrokes, IME conversion, candidate UI (e.g., IBus). |
| `InteractiveService` | `-1` | Services blocking other apps on response (e.g., Mihomo, nsncd, D-Bus broker). |
| `InteractiveHelper` | `+2` | On-demand helpers for foreground actions (e.g., thumbnailers, `llvm-symbolizer`). |
| `BackgroundApp` | `+3` | Background tasks with an interactive UI in one process (e.g., GUI qBittorrent). |
| `BuildWorker` | `+5` | Codegen, compiling, assembling, linking, object tools (e.g., Bison, `javac`, `objcopy`). |
| `BackgroundJob` | `+8` | Background packaging, runtime image builds, debuginfo, headless downloads. |
| `Maintenance` | `+10` | Updating rebuildable caches and indexes. |

Mihomo's interactive and bulk traffic share `InteractiveService` (`mihomo -t` may also match). Mutter, PipeWire, and WirePlumber manage their own thread priorities; LocalSearch keeps idle scheduling.

`java`, Python, Electron, shells, `make`, and `ninja` inherit caller/program settings. JDK rules match dedicated tool names; Java compilation in a Gradle daemon inherits the daemon's scheduling.

On NBook, `nix-daemon.service` runs `SCHED_BATCH` with up to 2 parallel local builds, 6 cores each. [Workstation Config](../tuning.nix) · [NBook Config](../../../../hosts/NBook/default.nix)

Inspect rules: `ananicy-cpp dump rules`. Check thread policies: `ps -L -p <PID> -o tid,cls,rtprio,ni,comm`. Check cgroup: `cat /proc/<PID>/cgroup`.

# uv 命令行工具

每个工具有自己的 `pyproject.toml`、`uv.lock` 和 `default.nix`。锁文件记录 Python 依赖，Nix 文件声明各工具所需的系统库和启动环境。各工具共用这一层的 [构建入口](default.nix)，可以各自更新。

在仓库根目录运行已有工具。

```sh
nix run .#remove-ai-watermarks -- --help
```

新增工具时，在本目录创建子目录并用 `uv lock --directory packages/uv-tools/<工具名>` 生成锁文件。工具的 `default.nix` 调用 `mkToolEnv`，再在本目录的 `default.nix` 中按名称导出。普通工具可以直接导出虚拟环境。需要 GPU 驱动等宿主机依赖的工具，可以在自己的启动脚本里补充运行环境。

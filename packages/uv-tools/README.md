# uv CLI Tools

Each tool has its own subdirectory with `pyproject.toml`, `uv.lock`, and `default.nix`. `uv.lock` pins Python dependencies; `default.nix` declares system libraries and runtime environment. All tools share this directory's [build entrypoint](default.nix) and update independently.

Run a tool from the repo root:

```sh
nix run .#remove-ai-watermarks -- --help
```

To add a tool, create a subdirectory and run `uv lock --directory packages/uv-tools/<tool-name>`. Call `mkToolEnv` in the tool's `default.nix`, then export it by name in this directory's `default.nix`. Standard tools export the venv directly; tools needing host dependencies (e.g., GPU drivers) wrap their binary to set the runtime environment.

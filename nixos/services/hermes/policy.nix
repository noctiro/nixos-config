{ lib, sandboxes, computerUse }:

let
  platforms = {
    cli = "hermes-cli";
    telegram = "hermes-telegram";
    weixin = "hermes-weixin";
    api_server = "hermes-api-server";
    acp = "hermes-acp";
    cron = "hermes-cron";
  };
  tools = lib.optional sandboxes "microsandbox" ++ lib.optional computerUse "computer_use";
in
if sandboxes then {
  toolsets = tools;
  platform_toolsets = lib.mapAttrs (platform: bundle:
    lib.optional (platform == "weixin") bundle ++ tools) platforms;
  # Disabling a platform bundle preserves its core tools. Suppress the host
  # capabilities themselves even when a session requests another preset.
  agent.disabled_toolsets = [
    "terminal" "file" "code_execution" "desktop_ui" "browser"
    "project" "catalog" "connections" "delegation" "skills" "cronjob" "kanban"
  ] ++ lib.optional (!computerUse) "computer_use";
  tools.tool_search.enabled = "off";
} else {
  platform_toolsets = lib.mapAttrs (_: bundle: lib.mkDefault [ bundle "computer_use" ]) platforms;
}

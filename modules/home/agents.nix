{ inputs, lib, ... }:

let
  agentsDotfiles = inputs.dotfiles + "/config/agents";
  skillsDir = agentsDotfiles + "/skills";

  skillNames = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir skillsDir)
  );

  skillTargets = [
    ".gemini/config/skills"
    ".agents/skills"
    ".claude/skills"
  ];

  # Link each skill directory individually so parent skills/ dirs stay writable
  # for tools like `rex` and `find-skills`.
  skillLinks = builtins.listToAttrs (
    lib.concatMap (
      target:
      map (name: lib.nameValuePair "${target}/${name}" { source = skillsDir + "/${name}"; }) skillNames
    ) skillTargets
  );
in
{
  home.file = {
    ".gemini/AGENTS.md".source = agentsDotfiles + "/AGENTS.md";
    ".claude/CLAUDE.md".source = agentsDotfiles + "/AGENTS.md";
    ".codex/AGENTS.md".source = agentsDotfiles + "/AGENTS.md";
    ".pi/agent/AGENTS.md".source = agentsDotfiles + "/AGENTS.md";
  }
  // skillLinks;
}

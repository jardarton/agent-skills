# agent-skills

Personal and curated third-party [Agent Skills](https://agentskills.io/) packaged as a small Nix flake so they can be shared across hosts and agent harnesses (Pi, Claude Code, Codex, Antigravity).

## Outputs

- `skills.<name>`: local skills from `./skills/<name>` (`commit`, `explain-code`, `github`, `tmux`)
- `skills.pstack.<name>`: the [pstack](https://github.com/cursor/plugins/tree/main/pstack) skills from `cursor/plugins` that work standalone (outside Cursor and without the rest of pstack), listed in `pstackStandalone` in `flake.nix`. All have `disable-model-invocation: true`; evaluation fails if upstream drops it.
- `skills.mattpocock.<name>`: curated skills from `mattpocock/skills` (`skills/{engineering,in-progress}/*`). These are upstream as-is, and some can still be invoked by the model. Use them through `lib.hideSkills pkgs s.mattpocock`, which adds `disable-model-invocation: true` to all of them.
- `skills.tstack.<name>`: skills from [`t3dotgg/tstack`](https://github.com/t3dotgg/tstack) (`skills/*`). Some call others (e.g. `full-send` uses `sol-loop`, `file-pr`, `babysit-pr`); see the upstream README.
- `lib.hideSkill pkgs name src`: returns a copy of a skill with `disable-model-invocation: true` added to `SKILL.md`
- `lib.hideSkills pkgs attrs`: applies `hideSkill` to an attrset of skills

## Usage

Add as a flake input:

```nix
inputs.agent-skills.url = "github:jardarton/agent-skills";
```

Pass selected skills to Pi profiles via `pi.skills` (in `pi-agent-wrapped`) or symlink them for other harnesses via Home Manager (`home.file.".agents/skills/<name>".source = ...`, `modules.home.ai.claude.skills.<name>.source = ...`):

```nix
let
  s = inputs.agent-skills.skills;
in
{
  pi.skills = [
    s.commit
    s.github
    s.pstack.tdd
  ] ++ builtins.attrValues (inputs.agent-skills.lib.hideSkills pkgs s.mattpocock);
}
```

# agent-skills

Personal and curated third-party [Agent Skills](https://agentskills.io/) packaged as a small Nix flake so they can be shared across hosts and agent harnesses (Pi, Claude Code, Codex, Antigravity).

## Outputs

- `skills.<name>`: local skills from `./skills/<name>` (`commit`, `explain-code`, `github`, `tmux`)
- `skills.pstack.<name>`: curated skills from `cursor/plugins` (`pstack/skills/*`)
- `skills.mattpocock.<name>`: curated skills from `mattpocock/skills` (`skills/{engineering,in-progress}/*`)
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

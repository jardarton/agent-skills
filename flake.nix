{
  description = "Personal and curated third-party Agent Skills";

  inputs = {
    cursor-plugins = {
      url = "github:cursor/plugins";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    tstack = {
      url = "github:t3dotgg/tstack";
      flake = false;
    };
  };

  outputs =
    {
      cursor-plugins,
      mattpocock-skills,
      tstack,
      ...
    }:
    let
      discoverSkills =
        dir:
        let
          entries = builtins.readDir dir;
          names = builtins.filter (
            name: entries.${name} == "directory" && builtins.pathExists (dir + "/${name}/SKILL.md")
          ) (builtins.attrNames entries);
        in
        builtins.listToAttrs (
          map (name: {
            inherit name;
            value = dir + "/${name}";
          }) names
        );

      ownSkills = discoverSkills ./skills;
      # pstack skills that work outside Cursor and without the rest of pstack.
      # Excluded skills call Cursor tools (Task, AskQuestion, ~/.cursor rules),
      # or other pstack skills that are not exposed here.
      pstackStandalone = [
        "blast-radius"
        "bro"
        "tdd"
        "technical-writing"
        "typescript-best-practices"
        "unslop"
        "principle-attack-the-premise"
        "principle-boundary-discipline"
        "principle-build-the-lever"
        "principle-encode-lessons-in-structure"
        "principle-exhaust-the-design-space"
        "principle-experience-first"
        "principle-fix-root-causes"
        "principle-foundational-thinking"
        "principle-guard-the-context-window"
        "principle-laziness-protocol"
        "principle-make-operations-idempotent"
        "principle-migrate-callers-then-delete-legacy-apis"
        "principle-minimize-reader-load"
        "principle-model-the-domain"
        "principle-never-block-on-the-human"
        "principle-outcome-oriented-execution"
        "principle-redesign-from-first-principles"
        "principle-separate-before-serializing-shared-state"
        "principle-sequence-verifiable-units"
        "principle-subtract-before-you-add"
        "principle-test-behavior-not-implementation"
        "principle-type-system-discipline"
      ];

      # Upstream already sets disable-model-invocation on these. Fail evaluation
      # if a skill disappears or loses it, rather than exposing it silently.
      requireHidden =
        name: src:
        let
          skillMd = src + "/SKILL.md";
        in
        if !builtins.pathExists skillMd then
          throw "agent-skills: pstack skill '${name}' no longer exists upstream"
        else if
          !builtins.elem "disable-model-invocation: true" (
            builtins.filter builtins.isString (builtins.split "\n" (builtins.readFile skillMd))
          )
        then
          throw "agent-skills: pstack skill '${name}' lost disable-model-invocation: true upstream"
        else
          src;

      pstackSkills = builtins.listToAttrs (
        map (name: {
          inherit name;
          value = requireHidden name (cursor-plugins + "/pstack/skills/${name}");
        }) pstackStandalone
      );
      mattpocockSkills =
        discoverSkills (mattpocock-skills + "/skills/engineering")
        // discoverSkills (mattpocock-skills + "/skills/in-progress");

      tstackSkills = discoverSkills (tstack + "/skills");

      hideSkill =
        pkgs: name: src:
        pkgs.runCommand "hidden-skill-${name}" { } ''
          cp -R ${src} "$out"
          chmod -R u+w "$out"
          skill_md="$out/SKILL.md"
          if ! grep -q '^disable-model-invocation:' "$skill_md"; then
            # Insert just before the closing frontmatter delimiter, so folded
            # multi-line descriptions (`description: >-`) stay intact.
            sed -i '2,/^---$/{/^---$/i disable-model-invocation: true
            }' "$skill_md"
          fi
        '';

      hideSkills = pkgs: attrs: builtins.mapAttrs (hideSkill pkgs) attrs;
    in
    {
      skills = ownSkills // {
        pstack = pstackSkills;
        mattpocock = mattpocockSkills;
        tstack = tstackSkills;
      };

      lib = {
        inherit hideSkill hideSkills;
      };
    };
}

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
  };

  outputs =
    {
      cursor-plugins,
      mattpocock-skills,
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
      pstackSkills = discoverSkills (cursor-plugins + "/pstack/skills");
      mattpocockSkills =
        discoverSkills (mattpocock-skills + "/skills/engineering")
        // discoverSkills (mattpocock-skills + "/skills/in-progress");

      hideSkill =
        pkgs: name: src:
        pkgs.runCommand "hidden-skill-${name}" { } ''
          cp -R ${src} "$out"
          chmod -R u+w "$out"
          skill_md="$out/SKILL.md"
          if ! grep -q '^disable-model-invocation:' "$skill_md"; then
            sed -i '/^description:/a disable-model-invocation: true' "$skill_md"
          fi
        '';

      hideSkills = pkgs: attrs: builtins.mapAttrs (hideSkill pkgs) attrs;
    in
    {
      skills = ownSkills // {
        pstack = pstackSkills;
        mattpocock = mattpocockSkills;
      };

      lib = {
        inherit hideSkill hideSkills;
      };
    };
}

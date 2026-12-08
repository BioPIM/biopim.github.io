{
  description = "BioPIM lab website (Jekyll / al-folio)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        ruby = pkgs.ruby;

        # Gemfile.lock is gitignored, so gems are resolved by bundler at
        # runtime and installed into ./vendor/bundle instead of via bundix.
        buildInputs = with pkgs; [
          ruby
          imagemagick
          nodejs
          mermaid-cli
          git
          gnumake
          gcc
          pkg-config
          libffi
          libyaml
          openssl
          zlib
        ];

        env = ''
          export BUNDLE_PATH="$PWD/vendor/bundle"
          export BUNDLE_BIN="$PWD/vendor/bundle/bin"
          export GEM_HOME="$PWD/vendor/bundle/ruby/${ruby.version.libDir}"
          export PATH="$BUNDLE_BIN:$PATH"
          export LANG=en_US.UTF-8
          export LC_ALL=C.UTF-8
        '';

        serve = pkgs.writeShellApplication {
          name = "serve";
          runtimeInputs = buildInputs;
          text = ''
            ${env}
            bundle check >/dev/null 2>&1 || bundle install
            exec bundle exec jekyll serve --livereload "$@"
          '';
        };

        build = pkgs.writeShellApplication {
          name = "build";
          runtimeInputs = buildInputs;
          text = ''
            ${env}
            bundle check >/dev/null 2>&1 || bundle install
            exec bundle exec jekyll build "$@"
          '';
        };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = buildInputs;
          shellHook = ''
            ${env}
            echo "Run 'bundle install' once, then 'bundle exec jekyll serve'."
          '';
        };

        apps = {
          default = { type = "app"; program = "${serve}/bin/serve"; };
          serve = { type = "app"; program = "${serve}/bin/serve"; };
          build = { type = "app"; program = "${build}/bin/build"; };
        };
      });
}

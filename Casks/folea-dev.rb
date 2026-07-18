cask "folea-dev" do
  version "ebc61a5b2ba0e6a5330d3fa10977779f60a9f746"
  sha256 "66b7b49a7c9b487f8f18f1d77d76e4ba929fbb285396defe67676d654ae77ea6"

  url "https://github.com/ivanovanatoliy/folea/archive/#{version}.zip"
  name "Folea Dev"
  desc "Development build of the keyboard-driven Typst note reader"
  homepage "https://github.com/ivanovanatoliy/folea"

  depends_on formula: "node@22"

  preflight do
    source = staged_path/"folea-#{version}"
    node_bin = HOMEBREW_PREFIX/"opt/node@22/bin"
    env = {
      "CSC_IDENTITY_AUTO_DISCOVERY" => "false",
      "FOLEA_COMMIT_SHA"            => version.to_s,
      "FOLEA_COMMIT_COUNT"          => "62",
      "FOLEA_BUILD_TIMESTAMP"       => "20260718193908",
      "FOLEA_SOURCE_BRANCH"         => "develop",
      "FOLEA_WORKFLOW_RUN_URL"      => "https://github.com/ivanovanatoliy/folea/actions/runs/29658193092",
      "PATH"                        => "#{node_bin}:#{ENV.fetch("PATH")}",
    }

    system_command "#{node_bin}/node",
                   args: ["scripts/prepare-development-build.mjs"], chdir: source, env: env
    system_command "#{node_bin}/npm", args: ["ci"], chdir: source, env: env
    system_command "#{node_bin}/npm",
                   args: ["version", "0.0.0-git.20260718193908.c00000062.ebc61a5", "--no-git-tag-version", "--allow-same-version"],
                   chdir: source, env: env
    system_command "#{node_bin}/npm", args: ["run", "build"], chdir: source, env: env
    system_command "#{node_bin}/npx",
                   args: ["electron-builder", "--dir", "--mac", "--#{Hardware::CPU.arm? ? "arm64" : "x64"}",
                          "--publish", "never"],
                   chdir: source, env: env

    app = source/"dist"/(Hardware::CPU.arm? ? "mac-arm64" : "mac")/"folea.app"
    system_command "/usr/bin/codesign", args: ["--force", "--deep", "--sign", "-", app]
  end

  app "folea-#{version}/dist/#{Hardware::CPU.arm? ? "mac-arm64" : "mac"}/folea.app", target: "Folea Dev.app"
  binary "#{appdir}/Folea Dev.app/Contents/MacOS/folea", target: "folea-dev"

  uninstall quit: "dev.folea.app"
end

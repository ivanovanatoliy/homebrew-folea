cask "folea-dev" do
  version "0826dc634b4ddb82cd19023a578fc1dc8a853f47"
  sha256 "dca6a19f7e768611cd6df9635d1b4e9b511876b21b9fdb2b45c1cb23cf5be4ce"

  url "https://github.com/ivanovanatoliy/folea/archive/#{version}.zip"
  name "folea"
  desc "Keyboard-driven, minimalist note manager for Typst notes"
  homepage "https://github.com/ivanovanatoliy/folea"

  depends_on formula: "node@22"

  preflight do
    source = staged_path/"folea-#{version}"
    node_bin = HOMEBREW_PREFIX/"opt/node@22/bin"
    env = {
      "CSC_IDENTITY_AUTO_DISCOVERY" => "false",
      "FOLEA_COMMIT_SHA"            => version.to_s,
      "FOLEA_COMMIT_COUNT"          => "76",
      "FOLEA_BUILD_TIMESTAMP"       => "20260725050339",
      "FOLEA_SOURCE_BRANCH"         => "develop",
      "FOLEA_WORKFLOW_RUN_URL"      => "https://github.com/ivanovanatoliy/folea/actions/runs/30145090988",
      "PATH"                        => "#{node_bin}:#{ENV.fetch("PATH")}",
    }

    system_command "#{node_bin}/node",
                   args: ["scripts/prepare-development-build.mjs"], chdir: source, env: env
    system_command "#{node_bin}/npm", args: ["ci"], chdir: source, env: env
    system_command "#{node_bin}/npm",
                   args: ["version", "0.0.0-git.20260725050339.c00000076.0826dc6", "--no-git-tag-version", "--allow-same-version"],
                   chdir: source, env: env
    system_command "#{node_bin}/npm", args: ["run", "build"], chdir: source, env: env
    system_command "#{node_bin}/npx",
                   args: ["electron-builder", "--dir", "--mac", "--#{Hardware::CPU.arm? ? "arm64" : "x64"}",
                          "--publish", "never"],
                   chdir: source, env: env

    app = source/"dist"/(Hardware::CPU.arm? ? "mac-arm64" : "mac")/"folea.app"
    system_command "/usr/bin/codesign", args: ["--force", "--deep", "--sign", "-", app]
  end

  app "folea-#{version}/dist/#{Hardware::CPU.arm? ? "mac-arm64" : "mac"}/folea.app", target: "folea.app"
  binary "#{appdir}/folea.app/Contents/MacOS/folea", target: "folea"

  uninstall quit: "dev.folea.app"
end

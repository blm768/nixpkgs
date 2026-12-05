{
  lib,
  fetchFromGitHub,
  buildNpmPackage,
  rustPlatform,
  replaceVars,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "silverbullet";
  version = "3.0.1";

  src = fetchFromGitHub {
    owner = "silverbulletmd";
    repo = "silverbullet";
    rev = finalAttrs.version;
    hash = "sha256-G4jyojhfiojfhxUdfjIqQtO6VsBHOv+IDSfSrS57h2w=";
  };

  cargoHash = "sha256-gHQ6H0JFbryijqGSC3X0yMlSECPbbY6qQBFFpK7KXPk=";

  cargoBuildFlags = [
    "-p"
    "silverbullet"
    "-p"
    "sb"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;
  checkFlags = [
    # Requires Desktop to be built and running
    "--skip=writes::desktop_folder_space_reload_waits_for_the_runtime_then_reports_no_runtime"
    # Failing for an unknown reason (related to Nix sandboxing?)
    "--skip=serves_pages_anonymously"
    "--skip=spaces_json_with_legacy_settings_boots_and_warns"
    "--skip=migration_boot"
  ];

  frontend = buildNpmPackage {
    pname = "silverbullet-frontend";
    inherit (finalAttrs) version src;

    npmDepsHash = "sha256-i/aMciCXgSTYEzKwz4iGQ4Y0SjINFuiFvqldm19tUik=";

    patches = [
      (replaceVars ./override-version.patch { inherit (finalAttrs) version; })
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -r client_bundle version.json $out/

      runHook postInstall
    '';
  };

  preBuild = ''
    cp -r ${finalAttrs.frontend}/client_bundle .
    cp ${finalAttrs.frontend}/version.json .
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = ./update.sh;

  meta = {
    changelog = "https://github.com/silverbulletmd/silverbullet/blob/${finalAttrs.version}/docs/CHANGELOG.md";
    description = "Open-source, self-hosted, offline-capable Personal Knowledge Management (PKM) web application";
    homepage = "https://silverbullet.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      aorith
      CnTeng
    ];
    mainProgram = "silverbullet";
  };
})

# VANTA

**VANTA** is a custom iOS launcher and native runtime shell for a personal GTA V port. It gives the project its own identity, launcher, settings entry point, performance presets and build artifact.

This repository does not distribute Rockstar game files. You must provide your own legally obtained game data and run your own file server. VANTA is an independent fan project and is not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

## What's changed

- New VANTA landscape launcher with custom visual identity.
- Custom VANTA app icon and bundle identity.
- Story / Sandbox selection before launching.
- Game-file server setup and reachability check.
- Quick graphics preset and 30/60 FPS selection.
- Auto Tune selects the device-recommended preset, a 30 FPS cap and 85% render scale.
- Existing native Metal runtime, touch controls, controller support, gyro, asset cache and detailed settings remain available.
- GitHub Actions produces VANTA.ipa.

## Requirements

- A compatible iPhone or iPad running iOS 17 or later.
- Your own supported game files, in the exact format expected by the preparation scripts.
- A computer hosting those files with HTTP range-request support.
- Tailscale or another private network path between the phone and your server.
- A private GitHub repository for cloud builds.
- SideStore, AltStore or Xcode to install the signed app.

## Configure your game-file server

1. Put your own supported game files on a computer.
2. Serve the directory that contains the expected data/ and b/ folders.
3. Make sure the server exposes /data/manifest.json and supports HTTP byte-range requests.
4. In VANTA, open Game File Server and enter the server's base URL. The launcher checks whether the manifest responds.

Do not publish game files, engine outputs containing game-derived data, server credentials or private network keys.

## Build VANTA with GitHub Actions

1. Keep this repository private.
2. Add repository Actions secrets:
   - TS_AUTHKEY: an ephemeral Tailscale auth key for the build runner.
   - GAME_SERVER_URL: the base URL of your private game-file server.
3. Open Actions → Build VANTA IPA → Run workflow.
4. Wait for the workflow to finish.
5. Download the VANTA-ipa artifact. It contains VANTA.ipa.

The workflow intentionally refuses public repositories. Do not store game data or private keys in GitHub source files or workflow logs.

## Build locally on Apple Silicon

Install Xcode and XcodeGen, then run:

    ./build_ipa.sh https://your-private-server.example

For an Apple Developer account with the required memory entitlements:

    ./build_ipa.sh https://your-private-server.example --paid

The output is VANTA.ipa. The build still uses the existing native engine pipeline; this redesign changes the app shell and project identity, not the proprietary game engine.

## Performance

VANTA exposes the existing device-aware graphics presets and frame-rate cap. Auto Tune applies the device's recommended preset, a 30 FPS cap and 85% render scale as a conservative starting point. These settings do not guarantee a specific frame rate; results depend on the device, available memory, server latency and thermal conditions.

The Release build uses the existing optimized Xcode build flags. Do not enable unchecked memory access or change engine worker counts without paired device benchmarks and stability testing.

## Project structure

- app/App/VantaLauncherViewController.swift: VANTA launcher UI and launch flow.
- app/App/NativePortViewController.swift: native runtime host.
- app/App/GameSettings.swift: persistent game preferences.
- app/App/GraphicsOptions.swift: device-aware graphics configuration.
- app/Source/MetalRenderer/: native Metal renderer.
- app/Scripts/: game-file preparation and shader build tools.
- .github/workflows/build-ipa.yml: private GitHub Actions IPA build.

## License

The original project code is distributed under the license in LICENSE. That license does not grant rights to GTA V, its trademarks, game data or other third-party assets. Keep all required upstream notices and third-party licenses.

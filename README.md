# Online setup of the Wusel Engine

Small programs that fetch the newest version of the [Wusel Engine](https://github.com/wusel-engine/wusel-engine),
check it and install it. **These addresses never change**, and what they lead to is always the newest version:

| System | |
|---|---|
| Windows | [Wusel-Engine-Online-Setup.exe](https://github.com/wusel-engine/setup/releases/latest/download/Wusel-Engine-Online-Setup.exe) (also as [ZIP](https://github.com/wusel-engine/setup/releases/latest/download/Wusel-Engine-Online-Setup.zip)) |
| Linux, macOS | `curl -fsSL https://github.com/wusel-engine/setup/releases/latest/download/Wusel-Engine-Online-Setup.sh \| sh` |
| Android | [Wusel-Engine-Android.apk](https://github.com/wusel-engine/wusel-engine/releases/latest/download/Wusel-Engine-Android.apk) is the app itself, always the newest |

No administrator is needed. The engine plays with the files of your own original games; it brings none.
All packages, also those that need no installation: [wusel.warpzone.gg/download](https://wusel.warpzone.gg/download).

## What they do

They load the package of the newest release and its `SHA256SUMS`, compare both, and start the setup of the engine.
On a Mac, where there is no such setup, they put the program into *Applications*. A damaged file is thrown away.
Nothing else is loaded, and nothing is sent anywhere.

## For developers

**The files of a release stay the same for as long as possible.** Windows (SmartScreen) and virus scanners know
programs by their fingerprint: a file that is new every day never gets a good name. So there is a new release here
only when the setup itself changes, not when there is a new version of the engine. What may change it learns from the
engine's release: the names `Wusel-Engine-Setup.exe`, `Wusel-Engine-Linux.tar.gz`, `Wusel-Engine-macOS.zip` and
`SHA256SUMS` stay, everything else is free.

- `windows/`: the program for Windows (Rust, only the system's own functions). `cargo test`, `cargo build --release`.
- `unix/Wusel-Engine-Online-Setup.sh`: the script for Linux and macOS. `unix/test.sh` tries it with a made-up release,
  `unix/test.sh real` also with the newest one.
- `WUSEL_RELEASES=<address>` lets all of them load from somewhere else, `WUSEL_LANG=<language>` speak another language.

Every push is tried on Windows, Linux and macOS. A new release:

1. Change it; for Windows count up the version in `windows/Cargo.toml`.
2. The workflow builds the program twice in different folders, compares both and says its SHA-256. Write that into
   `SHA256SUMS`: only the file named there is ever published. If it is the old one, nothing has changed for Windows.
3. Push a tag with the next number (`2`). The workflow puts the files into the release.

GPL-3.0-or-later, see `LICENSE`. Changes are welcome as pull requests.

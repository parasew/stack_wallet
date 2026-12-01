# Build branch: Salvium wallet library for iOS

Temporary branch, not for merging. It holds no app code; its one workflow builds the iOS
(device, arm64) Salvium wallet library that `cs_salvium` uses:

- `salvium/monero_c` `a63d46b74`, with its Salvium submodule at `v1.1.3c`
- `salvium-ios/patches/monero_c/`: `monero_c`'s Salvium patches rebased onto v1.1.3c, plus one build fix
- `salvium-ios/patches/wrapper-find-boost.patch`, `fix-av.patch` (from `cypherstack/cs_salvium`)
- `salvium-ios/patches/wallet/`: wallet patches, applied in order

`salvium-ios/prepare.sh` stops unless the prepared tree and the patched files match the
checksums next to it. The result is the artifact of the workflow run.

The library is a test build (`monero_c`'s Debug configuration), not a release.

# Private API

None.

Neither the upstream code (santacrab2/PKHeXMAUI `68e4729`) nor patches/0001-ios-build.patch calls an API that is not in the iOS SDK. Checked with a grep of the patched tree for `new Selector(`, `Class.GetHandle`, `objc_msgSend`, `DllImport`, `LibraryImport`, `PerformSelector` and `_`-prefixed KVC keys (0 hits, 2026-12-30).

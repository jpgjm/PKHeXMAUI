# PKHeXMAUI for iOS (SideStore)

Builds an IPA of [santacrab2/PKHeXMAUI](https://github.com/santacrab2/PKHeXMAUI) with GitHub Actions, without a Mac.
The upstream source is not stored here: the workflow fetches the commit in `UPSTREAM.txt`, applies `patches/`, builds the .NET MAUI iOS target without code signing and uploads an ad-hoc signed IPA. SideStore signs it again on install.

- Run: Actions → **Build PKHeXMAUI IPA** → Run workflow. The IPA is in the run's Artifacts.
- What the patch changes, how to update it: [docs/Overview.md](docs/Overview.md)
- APIs and behavior relied on: [docs/api/privateApi.md](docs/api/privateApi.md) (none), [docs/api/systemBehavior.md](docs/api/systemBehavior.md)

PKHeXMAUI is GPL-3.0 (see the upstream LICENSE.txt); the patches here are under the same license.

# svg-encoder

Encode a given SVG as less as necessary to make in work in (S)CSS

`main` builds the image in Woodpecker (`.woodpecker/`) and updates staging at
`https://svg-encoder.lab.michaelvogtherr.de` through `platform-deploy`. Eligible
pull requests get one of four fixed hosts (`svg-encoder-f1` to `svg-encoder-f4`
under `lab.michaelvogtherr.de`), published on the PR. Closing or merging the
PR frees its slot. Staging and previews require Authelia.

To release to `https://svg-encoder.com`, open **Production freigeben** in the
platform hub, review the staging build, and choose **Release starten**. The
production job promotes the confirmed image digest without rebuilding it.

GHCR images are `ghcr.io/dafailer/svg-encoder:X.Y.Z` from the root `VERSION`
file, plus `:latest` on the newest release. Open PRs tag `pr-<PR>`; CI deletes
those versions after merge, close, or draft. Staging and production keep using
digest pins. Do not bump `VERSION` for docs-only changes.

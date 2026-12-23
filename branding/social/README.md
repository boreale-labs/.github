# Social previews

One 1280 × 640 image per repository, to upload by hand (GitHub has no API for it): `https://github.com/boreale-labs/<repository>/settings`, then **Social preview** and **Edit**.

The nine repositories with a website use their site's own share image in English, `site/assets/social/en-US.jpg` in each repository, drawn by `tools/share_images.py` of `boreale-labs/boreale-site`: copy it here when the site redraws it. `boreale-kit` and `boreale-link` come from the brand kit in `boreale-labs/boreale` (`branding/<product>/social-preview.svg`); `boreale-site` is drawn from the same template here, and `.github` (the organization profile) is a card of its own with the organization avatar (`dot-github` is `.github`, a dot-file name being awkward to upload).

| Repository | File |
|---|---|
| PlayGuard, Pulka, Aurore, Atlas | `PlayGuard.jpg`, `Pulka.jpg`, `Aurore.jpg`, `Atlas.jpg` |
| boreale, boreale-site | `boreale.jpg`, `boreale-site.png` |
| boreale-kit, boreale-link, boreale-ha | `boreale-kit.png`, `boreale-link.png`, `boreale-ha.jpg` |
| lantern, lantern-bridge, lantern-sdk | `lantern.jpg`, `lantern-bridge.jpg`, `lantern-sdk.jpg` |
| .github | `dot-github.png` |

`glfw` is an upstream fork and has none.

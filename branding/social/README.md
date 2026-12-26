# Social previews

One 1280 × 640 image per repository, to upload by hand (GitHub has no API for it): `https://github.com/boreale-labs/<repository>/settings`, then **Social preview** and **Edit**.

The nine repositories with a website use their site's own share image in English, `site/assets/social/en-US.jpg` in each repository, drawn by `tools/share_images.py` of `boreale-labs/boreale-site`: copy it here when the site redraws it. The others are drawn by `tools/readme_banner.py --share` of the same repository, with the banner of their README. `dot-github` is `.github` (the organization profile), a dot-file name being awkward to upload.

| Repository | File |
|---|---|
| PlayGuard, Pulka, Aurore, Atlas | `PlayGuard.jpg`, `Pulka.jpg`, `Aurore.jpg`, `Atlas.jpg` |
| boreale, boreale-site | `boreale.jpg`, `boreale-site.jpg` |
| boreale-kit, boreale-link, boreale-ha | `boreale-kit.jpg`, `boreale-link.jpg`, `boreale-ha.jpg` |
| lantern, lantern-bridge, lantern-sdk | `lantern.jpg`, `lantern-bridge.jpg`, `lantern-sdk.jpg` |
| Sillage, Bivouac, bivouac-assets | `Sillage.jpg`, `Bivouac.jpg`, `bivouac-assets.jpg` |
| glfw, nanovg, stb, libromfs (forks) | `glfw.jpg`, `nanovg.jpg`, `stb.jpg`, `libromfs.jpg` |
| .github | `dot-github.jpg` |

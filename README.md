# .github

Organization-wide files for boreale-labs. The public profile is in [profile/README.md](profile/README.md); the avatar is in [branding/](branding/), the repositories' social previews in [branding/social/](branding/social/).

## Actions

- [`dkp-pacman`](.github/actions/dkp-pacman/action.yml): installs or updates devkitPro packages in a job that runs in a devkitPro image. pkg.devkitpro.org answers 403 to CI runners from time to time, so it retries with backoff, then falls back to the packages already installed, then to the sync database and packages cached by a run on the default branch. Repositories reference it pinned to a commit:

  ```yaml
  - uses: boreale-labs/.github/.github/actions/dkp-pacman@<commit sha>
    with:
      packages: devkitA64 switch-mbedtls
      key: switch
  ```

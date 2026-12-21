# .github

Organization-wide files for boreale-labs. The public profile is in [profile/README.md](profile/README.md); the avatar is in [branding/](branding/), the repositories' social previews in [branding/social/](branding/social/).

## Actions

- [`dkp-pacman`](.github/actions/dkp-pacman/action.yml): installs or updates devkitPro packages, or runs a command that calls `dkp-pacman` itself (`run:`, for an install script), in a job that runs in a devkitPro image. pkg.devkitpro.org answers 403 to CI runners from time to time, so every sync is retried with backoff, then redone offline from the sync database and packages cached by a run on the default branch, or accepted when the packages are installed already. Pull requests read the cache, only the default branch writes it. Repositories reference it pinned to a commit:

  ```yaml
  - uses: boreale-labs/.github/.github/actions/dkp-pacman@<commit sha>
    with:
      packages: devkitA64 switch-mbedtls
      key: switch
  ```

  With `run: sh install.sh` in place of `packages:` for a script that runs `dkp-pacman -Sy` itself.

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

### Releases

Three actions for the repositories released by [release-please](https://github.com/googleapis/release-please), pinned to a commit like the one above. None of them checks out or runs anything of a pull request. Each repository keeps its own workflows, so its required checks keep their names.

Releases are [immutable](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases): once published, a release takes no other file and its tag does not move. A repository that attaches files to its releases therefore publishes them through a draft:

1. `"draft": true` and `"force-tag-creation": true` in `release-please-config.json` (the tag exists at once, so the build and the next changelog find it);
2. the files attached to the draft, and only then `gh release edit "$TAG" --draft=false --latest`;
3. immutable releases turned on in the repository's settings.

A workflow that starts on `release: published` does not see a draft: call it from the release workflow instead. `gh release create` with the files on its command line is safe as it is.

- [`release-please`](.github/actions/release-please/action.yml): keeps the release pull request up to date and makes the release once it is merged, with the release app's token limited to contents, pull requests and issues of the repository. It tries again a minute after a failure, stops with an error when the app is missing, and with `prerelease: "true"` marks a new release as a pre-release until the caller has attached its files. Outputs: `release_created`, `tag_name`, `pr`.

  ```yaml
  on:
    push:
      branches: [ main ]
  permissions:
    contents: read
  jobs:
    release-please:
      runs-on: ubuntu-slim
      timeout-minutes: 10
      steps:
        - uses: boreale-labs/.github/.github/actions/release-please@<commit sha>
          with:
            client-id: ${{ vars.RELEASE_APP_CLIENT_ID }}
            private-key: ${{ secrets.RELEASE_APP_PRIVATE_KEY }}
  ```

  To try it, `dry-run: "true"` writes the pull request and the release it would make in the job's summary and changes nothing. It needs neither the app nor more than `contents: read` and `pull-requests: read`; `target-branch` reads the configuration of a branch before it is merged.

- [`changelog-sections.json`](.github/actions/release-please/changelog-sections.json): the changelog's sections. release-please cannot inherit them, so each `release-please-config.json` has a copy under `changelog-sections`, and the action warns when it differs.

- [`pr-title`](.github/actions/pr-title/action.yml): checks that the title is a conventional commit with a scope, of one of the types of that list. On `pull_request` (`opened`, `edited`, `synchronize`, `reopened`), with `pull-requests: read`.

- [`release-gate`](.github/actions/release-gate/action.yml): posts the commit status `release-ready`: success on an ordinary pull request, pending on the release one until it carries the `release-ready` label. It holds a release back only where the ruleset requires that status. On `pull_request` (`opened`, `reopened`, `synchronize`, `labeled`, `unlabeled`), with `statuses: write`. A repository with a check of its own calls it twice:

  ```yaml
  - uses: boreale-labs/.github/.github/actions/release-gate@<commit sha>
    id: gate
    with:
      own-check: "true"
  - uses: actions/checkout@<commit sha>
    if: steps.gate.outputs.check == 'true'
    with:
      persist-credentials: false
  - id: pins
    if: steps.gate.outputs.check == 'true'
    continue-on-error: true
    run: python3 tools/check_sources.py .
  - uses: boreale-labs/.github/.github/actions/release-gate@<commit sha>
    if: steps.gate.outputs.check == 'true'
    with:
      own-check: "true"
      result: ${{ steps.pins.outcome }}
  ```

  A fork's token cannot post a status: on a fork's pull request a maintainer has to post it.

`python3 -m unittest discover tests` tests them; the `release-actions` workflow also tries them on each change, without making a release.

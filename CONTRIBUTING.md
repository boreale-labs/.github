# Contributing to Boréale

Thanks for helping! This page is the default for every Boréale repository that does not have a `CONTRIBUTING.md` of its own. A repository with its own file (PlayGuard, for instance) follows that one; the rules below still apply where it is silent.

Everyone taking part follows the [code of conduct](CODE_OF_CONDUCT.md). For help rather than a change, open an issue or a discussion in the repository concerned. For a security problem, read the [security policy](SECURITY.md) first.

## Before you start

- **Look for an existing issue** in the repository. For anything bigger than a fix, open an issue (or a discussion) first, so the direction is agreed before you spend time on it.
- **One change, one pull request.** Small, focused pull requests are reviewed faster than large ones. Do not stack pull requests: wait for the first to be merged, then start the next from `main`.
- **Build and test locally.** Each repository's README says how; run its checks (tests, lint) before you push.

## Commits and pull requests

- **Branch** from `main`, named `type/topic` (`fix/console-tiles`, `feat/rail-collapse`, `docs/readme-install`).
- **Conventional Commits**, in English, for commit messages and pull request titles: `type(scope): summary`, with the types `feat`, `fix`, `docs`, `refactor`, `test`, `build`, `ci`, `chore`, `perf`. Release notes and version numbers are generated from them.
- **Sign your commits** (SSH or GPG). Repositories that protect `main` refuse unsigned commits. [GitHub explains how to set it up](https://docs.github.com/en/authentication/managing-commit-signature-verification/about-commit-signature-verification).
- **Fill in the pull request template** of the repository: say what changes and why, for someone who has not seen the diff; add screenshots when a screen changes. Use made-up game titles and first names in screenshots, examples and tests.
- **Merging.** Pull requests are **squash-merged** by default: the branch becomes one commit on `main`, titled like the pull request. A plain merge is used only when the commits are meant to stay separate; the pull request says which one it expects. Rebasing is not used.
- **CI must be green** on the last commit before a merge.

## Documentation and translations

A change that alters what a user sees updates the documentation and the website pages too, in every language the project carries. If you cannot write a translation, say so in the pull request and the maintainer will arrange it.

## What not to include

- Anything private: a PIN, a console serial number, a token, a full configuration file, an email address or a postal address. Use `example.org` for sample addresses.
- Anything you do not have the right to share under the repository's license.

## License

By contributing, you agree that your contribution is released under the license of the repository it goes to, stated in its `LICENSE` file.

# Security policy

## Reporting a vulnerability

Report privately through GitHub, from the **Security** tab of the repository concerned: **Report a vulnerability**. That opens a private advisory visible only to you and the maintainer. Please do not open a public issue or discussion: a flaw is useful to the wrong people from the moment it is readable.

Expect an acknowledgement within a few days. A confirmed report is fixed in a new release, and the advisory is published once that release is out.

Include, if you can: the project and its version, what a person gains, and the smallest sequence of steps that shows it. For a Switch app, add the firmware and Atmosphère versions.

If the repository has its own `SECURITY.md`, it lists what is in scope for that project and supersedes this page.

## Supported versions

The latest release of each project. Fixes are not backported.

## Out of scope

- Nintendo Switch custom firmware itself, and the Atmosphère project: report those to their own maintainers.
- Anything that needs physical access to the SD card, unless the repository's own policy says otherwise.
- Reports produced only by an automated scanner, without a way to reproduce them.

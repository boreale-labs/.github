// Says what release-please would do, in the log and the job's summary, with the
// library's read-only half: build… computes, only create… writes to GitHub.
import { randomUUID } from 'node:crypto';
import { appendFileSync } from 'node:fs';
import { GitHub, Manifest, VERSION } from 'release-please';

const { REPO, BRANCH, CONFIG_FILE, MANIFEST_FILE, GH_TOKEN, GITHUB_STEP_SUMMARY } = process.env;
const [owner, repo] = REPO.split('/');

const github = await GitHub.create({
  owner,
  repo,
  token: GH_TOKEN,
  defaultBranch: BRANCH || undefined,
});
const branch = github.repository.defaultBranch;
const load = () => Manifest.fromManifest(github, branch, CONFIG_FILE, MANIFEST_FILE);

// Commit subjects end up in the output: keep the runner from reading a line of
// them as a workflow command.
const guard = randomUUID();
console.log(`::stop-commands::${guard}`);
const releases = (await (await load()).buildReleases()).filter(Boolean);
const pulls = (await (await load()).buildPullRequests()).filter(Boolean);

const out = [
  `## release-please ${VERSION}, dry run on ${REPO} (${branch})`,
  '',
  'Nothing was created or changed.',
  '',
  ...(releases.length
    ? releases.map((r) => `- Would make the release \`${r.tag}\`.`)
    : ['- Would make no release: no merged release pull request is waiting for one.']),
  ...(pulls.length
    ? pulls.map((p) => `- Would open or update \`${p.title}\`, from \`${p.headRefName}\`.`)
    : ['- Would open no pull request: nothing to release since the last one.']),
  ...pulls.flatMap((p) => ['', `### ${p.title}`, '', p.body.toString()]),
  '',
].join('\n');
console.log(out);
console.log(`::${guard}::`);
if (GITHUB_STEP_SUMMARY) appendFileSync(GITHUB_STEP_SUMMARY, out);

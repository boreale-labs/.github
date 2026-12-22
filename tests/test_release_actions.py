"""Tests of the shared release actions: python3 -m unittest discover tests

The scripts run for real, with a stand-in for gh that records its calls.
"""

import json
import os
import pathlib
import re
import subprocess
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
ACTIONS = ROOT / ".github" / "actions"
SECTIONS = json.loads((ACTIONS / "release-please" / "changelog-sections.json").read_text(encoding="utf-8"))
SHA = "0123456789abcdef0123456789abcdef01234567"

FAKE_GH = """#!/bin/bash
printf '%s\\n' "$@" >> "$FAKE_DIR/calls"
[ -e "$FAKE_DIR/fail" ] && exit 1
[ -e "$FAKE_DIR/answer" ] && cat "$FAKE_DIR/answer"
exit 0
"""


class Case(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.dir = pathlib.Path(tmp.name)
        gh = self.dir / "gh"
        gh.write_text(FAKE_GH, encoding="utf-8")
        gh.chmod(0o755)

    def run_script(self, script, **env):
        return subprocess.run(
            ["bash", str(ACTIONS / script)],
            env={"PATH": f"{self.dir}:{os.environ['PATH']}", "FAKE_DIR": str(self.dir), **env},
            capture_output=True,
            text=True,
            check=False,
        )

    def calls(self):
        path = self.dir / "calls"
        return path.read_text(encoding="utf-8").splitlines() if path.exists() else []


class Gate(Case):
    def gate(self, ref="feat/x", labels=(), fork=False, own_check="false", result="", dry_run="false"):
        event = {
            "repository": {"full_name": "org/repo"},
            "pull_request": {
                "head": {"sha": SHA, "ref": ref, "repo": {"full_name": "someone/repo" if fork else "org/repo"}},
                "labels": [{"name": name} for name in labels],
            },
        }
        (self.dir / "event.json").write_text(json.dumps(event), encoding="utf-8")
        output = self.dir / "output"
        output.write_text("", encoding="utf-8")
        done = self.run_script(
            "release-gate/gate.sh",
            GITHUB_EVENT_PATH=str(self.dir / "event.json"),
            GITHUB_OUTPUT=str(output),
            GITHUB_REPOSITORY="org/repo",
            GITHUB_SERVER_URL="https://github.com",
            GITHUB_RUN_ID="1",
            OWN_CHECK=own_check,
            RESULT=result,
            DRY_RUN=dry_run,
        )
        outputs = dict(line.split("=", 1) for line in output.read_text(encoding="utf-8").splitlines())
        return done, outputs

    RELEASE = "release-please--branches--main--components--kit"

    def assert_posted(self, state):
        self.assertIn(f"repos/org/repo/statuses/{SHA}", self.calls())
        self.assertIn(f"state={state}", self.calls())
        self.assertIn("context=release-ready", self.calls())

    def test_ordinary_pull_request(self):
        done, outputs = self.gate()
        self.assertEqual((done.returncode, outputs), (0, {"state": "success", "check": "false"}))
        self.assert_posted("success")

    def test_release_waits_for_the_label(self):
        # Another label, or a result given too early, does not open the gate.
        for extra in ({}, {"labels": ["autorelease: pending"]}, {"own_check": "true", "result": "success"}):
            with self.subTest(extra):
                done, outputs = self.gate(ref=self.RELEASE, **extra)
                self.assertEqual((done.returncode, outputs), (0, {"state": "pending", "check": "false"}))
        self.assertNotIn("state=success", self.calls())

    def test_labelled_release(self):
        done, outputs = self.gate(ref=self.RELEASE, labels=["release-ready"])
        self.assertEqual((done.returncode, outputs), (0, {"state": "success", "check": "false"}))

    def test_own_check(self):
        for result, code, expected in (
            ("", 0, {"state": "pending", "check": "true"}),
            ("success", 0, {"state": "success", "check": "false"}),
            ("failure", 1, {"state": "failure", "check": "false"}),
            ("skipped", 1, {"state": "failure", "check": "false"}),
            ("cancelled", 1, {"state": "failure", "check": "false"}),
        ):
            with self.subTest(result):
                done, outputs = self.gate(
                    ref=self.RELEASE, labels=["release-ready"], own_check="true", result=result
                )
                self.assertEqual((done.returncode, outputs), (code, expected))
                self.assertIn(f"state={expected['state']}", self.calls())

    def test_dry_run_posts_nothing(self):
        done, outputs = self.gate(ref=self.RELEASE, dry_run="true")
        self.assertEqual((done.returncode, outputs["state"], self.calls()), (0, "pending", []))

    def test_post_refused(self):
        (self.dir / "fail").touch()
        self.assertEqual(self.gate()[0].returncode, 1)
        done, _ = self.gate(fork=True)
        self.assertEqual(done.returncode, 0)
        self.assertIn("::warning::", done.stdout)

    def test_hostile_branch_and_label_are_only_data(self):
        mark = self.dir / "ran"
        evil = f'$(touch {mark})`touch {mark}`"; touch {mark}; #\nstate=success'
        done, outputs = self.gate(ref=self.RELEASE + evil, labels=[evil])
        self.assertEqual((done.returncode, outputs["state"]), (0, "pending"))
        self.assertFalse(mark.exists())
        self.assertNotIn("touch", done.stdout + "".join(self.calls()))

    def test_other_events_and_misspelt_switch(self):
        (self.dir / "push.json").write_text("{}", encoding="utf-8")
        env = {"GITHUB_EVENT_PATH": str(self.dir / "push.json"), "OWN_CHECK": "false", "RESULT": ""}
        self.assertEqual(self.run_script("release-gate/gate.sh", DRY_RUN="false", **env).returncode, 1)
        self.assertEqual(self.gate(dry_run="yes")[0].returncode, 1)


class Inputs(Case):
    def check(self, dry_run="false", prerelease="false", client_id="id", has_key="true"):
        return self.run_script(
            "release-please/check-inputs.sh",
            DRY_RUN=dry_run, PRERELEASE=prerelease, CLIENT_ID=client_id, HAS_KEY=has_key,
        )

    def test_complete(self):
        self.assertEqual(self.check().returncode, 0)

    def test_missing_app(self):
        done = self.check(client_id="", has_key="false")
        self.assertEqual(done.returncode, 1)
        self.assertIn("RELEASE_APP_CLIENT_ID", done.stdout)
        self.assertIn("RELEASE_APP_PRIVATE_KEY", done.stdout)
        self.assertNotIn("RELEASE_APP_CLIENT_ID", self.check(has_key="false").stdout)

    def test_dry_run_needs_no_app(self):
        self.assertEqual(self.check(dry_run="true", client_id="", has_key="false").returncode, 0)

    def test_misspelt_switch(self):
        self.assertEqual(self.check(dry_run="True").returncode, 1)
        self.assertEqual(self.check(prerelease="").returncode, 1)


class Sections(Case):
    def compare(self, config):
        (self.dir / "answer").write_text(config, encoding="utf-8")
        done = self.run_script("release-please/check-sections.sh", REPO="org/repo", BRANCH="", CONFIG_FILE="c.json")
        self.assertEqual(done.returncode, 0)
        return "::warning" not in done.stdout

    def test_compare(self):
        other = [*SECTIONS[:-1], {"type": "docs", "section": "Docs"}]
        package = {"packages": {".": {"changelog-sections": SECTIONS}}}
        self.assertTrue(self.compare(json.dumps({"changelog-sections": SECTIONS, "packages": {".": {}}})))
        self.assertTrue(self.compare(json.dumps(package)))
        self.assertFalse(self.compare(json.dumps({"changelog-sections": other})))
        self.assertFalse(self.compare(json.dumps({"changelog-sections": other, **package})))
        self.assertFalse(self.compare(json.dumps({"packages": {".": {}}})))
        self.assertFalse(self.compare("not json"))

    def test_unreadable_configuration(self):
        (self.dir / "fail").touch()
        self.assertFalse(self.compare(""))


class Agreement(unittest.TestCase):
    def test_pr_title_accepts_the_types_of_the_changelog(self):
        text = (ACTIONS / "pr-title" / "action.yml").read_text(encoding="utf-8")
        block = re.search(r"types: \|\n((?: {10}\w+\n)+)", text)
        self.assertEqual(block.group(1).split(), [s["type"] for s in SECTIONS])

    def test_both_tries_run_the_same_release_please(self):
        text = (ACTIONS / "release-please" / "action.yml").read_text(encoding="utf-8")
        used = re.findall(r"uses: googleapis/release-please-action@(\w+)", text)
        self.assertEqual((len(used), len(set(used))), (2, 1))


if __name__ == "__main__":
    unittest.main()

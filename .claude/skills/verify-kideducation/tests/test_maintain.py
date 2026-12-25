"""control-kideducation maintain 的測試：每日維護（V4）。

git 用真的（暫存資料夾裡的 bare repo 當 origin），範圍防護才是在真實的 git 狀態上驗證；
claude、gh、launchctl、osascript、模擬器一律是假的，不連網、不碰 launchd。
執行：python3 -m unittest discover .claude/skills/verify-kideducation/tests
"""

import contextlib
import datetime
import importlib.machinery
import importlib.util
import io
import json
import os
import signal
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path
from unittest import mock

CLI = Path(__file__).resolve().parents[1] / "control-kideducation"
_loader = importlib.machinery.SourceFileLoader("control_kideducation_maintain", str(CLI))
_spec = importlib.util.spec_from_loader("control_kideducation_maintain", _loader)
ck = importlib.util.module_from_spec(_spec)
_loader.exec_module(ck)

NOW = datetime.datetime(2026, 9, 30, 3, 17, 0, tzinfo=ck.TZ)
SKILL = ".claude/skills/verify-kideducation"
GIT_ID = ["-c", "user.name=test", "-c", "user.email=test@example.invalid"]


def git(cwd, *args):
    return subprocess.run(["git", *GIT_ID, *args], cwd=cwd, capture_output=True, text=True, check=True).stdout


class HybridRunner(ck.Runner):
    """git 走真的 subprocess；其他外部命令只記錄，回傳預先寫好的結果。"""

    def __init__(self):
        self.calls = []
        self.agent = None           # 假的 claude：拿到 clone 路徑後改檔、commit、寫 run notes
        self.agent_code = 0         # claude 的結束碼；None＝逾時
        self.agent_tail = "You've hit your session limit"  # 非 0 結束時 log 的最後一行
        self.open_prs = []          # gh pr list 回傳的 headRefName
        self.gh_list_fails = False
        self.pr_create_fails = False
        self.wrapper_commit_fails = False
        self.ps_command = ""        # ps -p <pid> -o command= 的輸出（鎖裡的 PID 是不是每日維護）
        self.pmset_batt = "Now drawing from 'AC Power'\n"
        self.ioreg_clamshell = '"AppleClamshellState" = No\n"AppleClamshellCausesSleep" = No\n'

    def run(self, cmd, cwd=None, input=None, env=None, timeout=None):
        if cmd[0] == "git" and self.wrapper_commit_fails and "commit" in cmd:
            return ck.Result(1, "", "fatal: unable to write commit")
        if cmd[0] == "git":
            return super().run(cmd, cwd=cwd, input=input, env=env)
        self.calls.append(list(cmd))
        if cmd[:2] == ["ps", "-p"]:
            return ck.Result(0, self.ps_command, "")
        if cmd == ["/usr/bin/pmset", "-g", "batt"]:
            return ck.Result(0, self.pmset_batt, "")
        if cmd == ["/usr/sbin/ioreg", "-r", "-k", "AppleClamshellState", "-d", "4"]:
            return ck.Result(0, self.ioreg_clamshell, "")
        if cmd[:3] == ["/fake/gh", "pr", "list"]:
            if self.gh_list_fails:
                return ck.Result(1, "", "network down")
            return ck.Result(0, json.dumps([{"headRefName": h} for h in self.open_prs]), "")
        if cmd[:3] == ["/fake/gh", "pr", "create"]:
            if self.pr_create_fails:
                return ck.Result(1, "", "GraphQL error")
            return ck.Result(0, "https://github.com/godmosword/project-kid-education/pull/99\n", "")
        return ck.Result(0, "", "")

    def run_logged(self, cmd, log_path, cwd=None, env=None, timeout=None):
        self.calls.append(list(cmd))
        Path(log_path).write_text("fake claude log\n" + (self.agent_tail + "\n" if self.agent_code == 1 else ""))
        if self.agent:
            self.agent(Path(cwd))
        return self.agent_code

    def ran(self, *words):
        return [c for c in self.calls if all(w in c for w in words)]


class MaintainBase(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        self.home = root / "home"
        self.home.mkdir()
        seed = self.checkout = root / "seed"  # 當作 Michael 平常工作的 checkout（install 從這裡跑）
        (seed / SKILL / "references").mkdir(parents=True)
        (seed / SKILL / "SKILL.md").write_text("# verify\n")
        (seed / SKILL / "maintain").mkdir()
        (seed / SKILL / "maintain" / "run-daily.sh").write_text("#!/bin/bash\n")
        (seed / SKILL / "maintain" / "maintain-settings.json").write_text("{}\n")
        (seed / "app").mkdir()
        (seed / "app" / "A.swift").write_text("let a = 1\n")
        (seed / ".gitignore").write_text(".verify/\n")
        git(seed, "init", "-q", "-b", "main")
        git(seed, "add", "-A")
        git(seed, "commit", "-q", "-m", "seed")
        self.origin = root / "origin.git"
        subprocess.run(["git", "clone", "-q", "--bare", str(seed), str(self.origin)], check=True)
        self.clone = self.home / "kideducation-maintain" / "project-kid-education"
        subprocess.run(["git", "clone", "-q", str(self.origin), str(self.clone)], check=True)
        self.runner = HybridRunner()
        self.ctx = ck.Context(repo=self.clone, home=self.home, runner=self.runner, now=lambda: NOW,
                              kill=lambda pid, sig: None, sleep=lambda s: None, which=lambda name: f"/fake/{name}")
        ck.write_json(self.home / "kideducation-maintain" / "config.json",
                      {"claude": "/fake/claude", "gh": "/fake/gh", "python": "/fake/python3",
                       "git_name": "maintain-bot", "git_email": "bot@example.invalid"})
        # 維護模組自己查 claude 在不在：換成「/fake/ 開頭的都在」
        self.claude_exists = mock.patch.object(sys.modules["kideducation_maintain"], "tool_exists", lambda path: str(path).startswith("/fake/"))
        self.claude_exists.start()

    def tearDown(self):
        self.claude_exists.stop()
        self.tmp.cleanup()

    def fresh(self):
        """subTest 之間換一個全新的 origin／clone。"""
        self.tearDown()
        self.setUp()

    def call(self, *argv):
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
            code = ck.main(list(argv), self.ctx)
        return code, json.loads(out.getvalue())

    # 假 agent 的動作
    @staticmethod
    def notes(clone, outcome):
        (clone / ".verify").mkdir(exist_ok=True)
        (clone / ".verify" / "maintain-notes.md").write_text(f"outcome: {outcome}\n- 涵蓋：map\n")

    @staticmethod
    def propose(clone, rel, text="改了\n"):
        """agent 的提案：完整檔案寫到 .verify/maintain-proposed/<相對於 skill 目錄的路徑>。"""
        path = clone / ".verify" / "maintain-proposed" / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(text) if isinstance(text, bytes) else path.write_text(text)

    @staticmethod
    def commit(clone, rel, text="改了\n", message="docs: fix"):
        path = clone / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(text) if isinstance(text, bytes) else path.write_text(text)
        git(clone, "add", "-A", "--", rel)
        git(clone, "commit", "-q", "-m", message)

    def remote_branches(self):
        return git(self.origin, "branch", "--list", "maintain/*").split()


class InstallTests(MaintainBase):
    def setUp(self):
        super().setUp()
        self.ctx.repo = self.checkout

    def test_install_dry_run_prints_plist_and_writes_nothing(self):
        code, out = self.call("maintain", "install", "--dry-run")
        self.assertEqual(code, 0, out)
        self.assertIn("<integer>21</integer>", out["plist"])
        self.assertIn("<integer>17</integer>", out["plist"])
        self.assertIn("每天 21:17", out["schedule"])
        self.assertTrue(out["plist_path"].endswith("LaunchAgents/com.godmosword.kideducation.maintain-verify.plist"))
        self.assertFalse((self.home / "Library/LaunchAgents").exists())
        self.assertFalse(self.runner.ran("launchctl"))

    def test_install_then_uninstall(self):
        code, out = self.call("maintain", "install")
        self.assertEqual(code, 0, out)
        plist = self.home / "Library/LaunchAgents/com.godmosword.kideducation.maintain-verify.plist"
        bootstrap = self.home / "kideducation-maintain/bin/run-daily.sh"
        self.assertTrue(plist.exists() and bootstrap.exists())
        self.assertTrue(os.access(bootstrap, os.X_OK))
        config = json.loads((self.home / "kideducation-maintain/config.json").read_text())
        self.assertIn("git_email", config)
        self.assertTrue(self.runner.ran("launchctl", "bootstrap"))
        code, out = self.call("maintain", "uninstall")
        self.assertEqual(code, 0, out)
        self.assertFalse(plist.exists() or bootstrap.exists())
        self.assertTrue(self.runner.ran("launchctl", "bootout"))
        self.assertTrue(self.clone.exists(), "uninstall 不刪專用 clone")

    def test_install_refuses_without_claude(self):
        self.ctx.which = lambda name: None
        code, _ = self.call("maintain", "install", "--dry-run")
        self.assertEqual(code, ck.EXIT_ENV)


class RunOutcomeTests(MaintainBase):
    def test_clean(self):
        self.runner.agent = lambda c: self.notes(c, "clean")
        code, out = self.call("maintain", "run")
        self.assertEqual(out["outcome"], "clean", out)
        self.assertEqual(code, 0)
        self.assertFalse(self.runner.ran("/fake/gh", "pr", "create"))
        self.assertEqual(self.remote_branches(), [])
        self.assertTrue((self.home / "Library/Logs/kideducation-maintain/2026-09-30.log").exists())
        self.assertTrue(self.runner.ran("sim", "shutdown"), "一律關掉 KidEducation-Maintain")
        self.assertTrue(self.runner.ran("sim", "text-size", "default"), "關掉前把字級改回預設")

    def test_changed_pushes_branch_and_opens_draft_pr(self):
        def agent(c):
            self.propose(c, "references/map.md", "# 地圖\n新的說明\n")
            self.notes(c, "changed")
        self.runner.agent = agent
        code, out = self.call("maintain", "run")
        self.assertEqual(out["outcome"], "changed", out)
        self.assertEqual(out["pr"], "https://github.com/godmosword/project-kid-education/pull/99")
        self.assertEqual(self.remote_branches(), ["maintain/verify-kideducation-2026-09-30"])
        create = self.runner.ran("/fake/gh", "pr", "create")[0]
        self.assertIn("--draft", create)
        self.assertFalse(self.runner.ran("evidence", "publish"), "每日維護不發布證據")
        log = git(self.origin, "log", "-1", "--format=%an|%s", "maintain/verify-kideducation-2026-09-30")
        self.assertEqual(log.strip(), "maintain-bot|docs: 每日維護 2026-09-30：1 個驗證文件修正", "commit 由 wrapper 用 repo 身分建立")
        self.assertEqual(git(self.origin, "show", f"maintain/verify-kideducation-2026-09-30:{SKILL}/references/map.md"), "# 地圖\n新的說明\n")

    def test_agent_runs_on_maintain_simulator_with_publish_disabled(self):
        seen = {}
        original = self.runner.run_logged

        def spy(cmd, log_path, cwd=None, env=None, timeout=None):
            seen.update(env or {})
            seen["timeout"] = timeout
            return original(cmd, log_path, cwd=cwd, env=env, timeout=timeout)
        self.runner.run_logged = spy
        self.runner.agent = lambda c: self.notes(c, "clean")
        self.call("maintain", "run")
        self.assertEqual(seen["KIDEDUCATION_SIM"], "KidEducation-Maintain")
        self.assertEqual(seen["KIDEDUCATION_MAINTAIN_AGENT"], "1")
        self.assertEqual(seen["timeout"], 90 * 60)

    def test_no_push_keeps_changes_local(self):
        def agent(c):
            self.propose(c, "SKILL.md")
            self.notes(c, "changed")
        self.runner.agent = agent
        _, out = self.call("maintain", "run", "--no-push")
        self.assertEqual(out["outcome"], "changed")
        self.assertIsNone(out["pr"])
        self.assertEqual(self.remote_branches(), [])

    def test_existing_maintain_pr_or_failed_query_means_no_new_pr(self):
        for name, attr, value in (("open-pr", "open_prs", ["maintain/verify-kideducation-2026-09-29"]),
                                  ("query-fails", "gh_list_fails", True)):
            with self.subTest(case=name):
                self.fresh()
                setattr(self.runner, attr, value)

                def agent(c):
                    self.propose(c, "SKILL.md")
                    self.notes(c, "changed")
                self.runner.agent = agent
                _, out = self.call("maintain", "run")
                self.assertEqual(out["outcome"], "changed", out)
                self.assertIsNone(out["pr"])
                self.assertEqual(self.remote_branches(), [])

    def test_skips_when_on_battery_with_clamshell_closed_darkwake(self):
        self.runner.pmset_batt = "Now drawing from 'Battery Power'\n"
        self.runner.ioreg_clamshell = '"AppleClamshellState" = Yes\n"AppleClamshellCausesSleep" = Yes\n'
        self.runner.agent = lambda c: self.fail("電池闔蓋 DarkWake 不應啟動 claude")
        code, out = self.call("maintain", "run")
        self.assertEqual(code, 0, out)
        self.assertEqual(out["outcome"], "skip", out)
        self.assertIn("DarkWake", out["reason"])
        self.assertEqual(out["consecutive_blocked"], 0)
        self.assertFalse((self.home / "kideducation-maintain/.lock").exists(), "skip 後要釋放鎖")

    def test_runs_when_on_ac_power_or_external_display(self):
        cases = (
            ("ac-clamshell", "Now drawing from 'AC Power'\n", '"AppleClamshellState" = Yes\n"AppleClamshellCausesSleep" = Yes\n'),
            ("battery-open", "Now drawing from 'Battery Power'\n", '"AppleClamshellState" = No\n"AppleClamshellCausesSleep" = No\n'),
            ("battery-docked", "Now drawing from 'Battery Power'\n", '"AppleClamshellState" = Yes\n"AppleClamshellCausesSleep" = No\n'),
        )
        for name, batt, clamshell in cases:
            with self.subTest(case=name):
                self.fresh()
                self.runner.pmset_batt = batt
                self.runner.ioreg_clamshell = clamshell
                self.runner.agent = lambda c: self.notes(c, "clean")
                code, out = self.call("maintain", "run")
                self.assertEqual((code, out["outcome"]), (0, "clean"), out)


class GuardTests(MaintainBase):
    def assert_blocked(self, agent, why):
        self.runner.agent = agent
        code, out = self.call("maintain", "run")
        self.assertEqual(out["outcome"], "blocked", out)
        self.assertIn(why, out["reason"])
        self.assertNotEqual(code, 0)
        self.assertEqual(self.remote_branches(), [], "blocked 一律不 push")
        self.assertFalse(self.runner.ran("/fake/gh", "pr", "create"))
        self.assertNotIn("maintain/verify-kideducation-2026-09-30", git(self.clone, "branch", "--list"), "blocked 要刪掉本機分支")

    def test_scope_violations(self):
        def outside_commit(c):
            self.commit(c, "app/A.swift", "let a = 2\n")
            self.notes(c, "changed")

        def untracked_outside(c):
            (c / "app" / "New.swift").write_text("x\n")
            self.notes(c, "clean")

        def staged_uncommitted(c):
            (c / SKILL / "SKILL.md").write_text("staged\n")
            git(c, "add", f"{SKILL}/SKILL.md")
            self.notes(c, "clean")

        def dirty_inside(c):
            self.commit(c, f"{SKILL}/SKILL.md")
            (c / SKILL / "SKILL.md").write_text("not committed\n")
            self.notes(c, "changed")

        def rename_out(c):
            git(c, "mv", f"{SKILL}/SKILL.md", "SKILL.md")
            git(c, "commit", "-q", "-m", "mv")
            self.notes(c, "changed")

        def delete_outside(c):
            git(c, "rm", "-q", "app/A.swift")
            git(c, "commit", "-q", "-m", "rm")
            self.notes(c, "changed")

        def symlink_inside(c):
            os.symlink("/etc/hosts", c / SKILL / "hosts")
            git(c, "add", f"{SKILL}/hosts")
            git(c, "commit", "-q", "-m", "link")
            self.notes(c, "changed")

        for agent in (outside_commit, untracked_outside, staged_uncommitted, dirty_inside, rename_out, delete_outside, symlink_inside):
            with self.subTest(agent=agent.__name__):
                self.fresh()
                self.assert_blocked(agent, "scope")

    def test_harness_files_are_off_limits(self):
        """每日 agent 只改文件；改到 harness（含防護本身）一律 blocked。"""
        for rel in ("control-kideducation", "lib/kideducation_core.py", "lib/kideducation_maintain.py", "maintain/maintain-settings.json",
                    "tests/test_maintain.py"):
            with self.subTest(rel=rel):
                self.fresh()

                def agent(c, rel=rel):
                    self.propose(c, rel, "# weakened\n")
                    self.notes(c, "changed")
                self.assert_blocked(agent, "scope")

    def test_only_markdown_in_references(self):
        for rel in ("references/test_x.py", "references/run.sh", "references/data.json", "references/notes.txt"):
            with self.subTest(rel=rel):
                self.fresh()

                def agent(c, rel=rel):
                    self.propose(c, rel, "print('x')\n")
                    self.notes(c, "changed")
                self.assert_blocked(agent, "scope")

    def test_binary_file_blocks(self):
        def agent(c):
            self.propose(c, "references/pic.md", b"\x89PNG\x00\x01secret")  # 副檔名是 .md 但內容是二進位
            self.notes(c, "changed")
        self.assert_blocked(agent, "binary")

    def test_pr_create_failure_is_blocked(self):
        self.runner.pr_create_fails = True

        def agent(c):
            self.propose(c, "SKILL.md")
            self.notes(c, "changed")
        self.runner.agent = agent
        code, out = self.call("maintain", "run")
        self.assertEqual(out["outcome"], "blocked", out)
        self.assertIn("PR", out["reason"])
        self.assertEqual(out["consecutive_blocked"], 1)

    def test_leak_in_diff_blocks(self):
        for text in ("見 /Users/someone/project\n", "token ghp_" + "a" * 36 + "\n", "-----BEGIN OPENSSH PRIVATE KEY-----\n"):
            with self.subTest(text=text[:12]):
                self.fresh()

                def agent(c, text=text):
                    self.propose(c, "SKILL.md", text)
                    self.notes(c, "changed")
                self.assert_blocked(agent, "leak")

    def test_agent_commit_is_blocked_even_inside_docs(self):
        """agent 不准 commit（commit 訊息、作者不受 wrapper 控制）；只能提案。"""
        def agent(c):
            self.commit(c, f"{SKILL}/SKILL.md", message="docs: fix")
            self.notes(c, "changed")
        self.assert_blocked(agent, "scope")

    def test_proposal_problems(self):
        def symlink(c):
            (c / ".verify" / "maintain-proposed" / "references").mkdir(parents=True)
            os.symlink("/etc/hosts", c / ".verify" / "maintain-proposed" / "references" / "hosts.md")
            self.notes(c, "changed")

        def identical(c):
            self.propose(c, "SKILL.md", "# verify\n")
            self.notes(c, "changed")

        def control_chars(c):
            self.propose(c, "SKILL.md", "看起來是文字\x01\x02\x1b[31m\n")
            self.notes(c, "changed")

        for agent, why in ((symlink, "scope"), (identical, "提案"), (control_chars, "binary")):
            with self.subTest(agent=agent.__name__):
                self.fresh()
                self.assert_blocked(agent, why)

    def test_symlink_in_target_tree_is_not_followed(self):
        """repo 裡若有指向外面的 symlink 資料夾，套用提案時不能寫穿到外面。"""
        outside = Path(self.tmp.name) / "outside"
        outside.mkdir()
        (self.clone / SKILL / "references").mkdir(exist_ok=True)
        os.symlink(str(outside), self.clone / SKILL / "references" / "ext")
        git(self.clone, "add", f"{SKILL}/references/ext")
        git(self.clone, "commit", "-q", "-m", "link")
        git(self.clone, "push", "-q", "origin", "HEAD:main")

        def agent(c):
            self.propose(c, "references/ext/doc.md", "# 寫穿\n")
            self.notes(c, "changed")
        self.assert_blocked(agent, "symlink")
        self.assertFalse((outside / "doc.md").exists(), "不得寫到 skill 目錄外")

    def test_wrapper_commit_failure_is_blocked(self):
        self.runner.wrapper_commit_fails = True

        def agent(c):
            self.propose(c, "SKILL.md", "# 新內容\n")
            self.notes(c, "changed")
        self.assert_blocked(agent, "commit")

    def test_notes_must_match_git_state(self):
        cases = {
            "missing": lambda c: None,
            "clean-but-proposed": lambda c: (self.propose(c, "SKILL.md"), self.notes(c, "clean")),
            "changed-but-nothing": lambda c: self.notes(c, "changed"),
        }
        for name, agent in cases.items():
            with self.subTest(case=name):
                self.fresh()
                self.assert_blocked(agent, "notes")

    def test_agent_failure_timeout_and_missing_claude(self):
        for name, prepare, why in (
                ("exit", lambda: setattr(self.runner, "agent_code", 1), "session limit"),
                ("timeout", lambda: setattr(self.runner, "agent_code", None), "timeout"),
                ("missing", lambda: ck.write_json(self.home / "kideducation-maintain/config.json", {"claude": "/gone/claude", "gh": "/fake/gh"}),
                 "claude")):
            with self.subTest(case=name):
                self.fresh()
                prepare()
                self.assert_blocked(lambda c: self.notes(c, "clean"), why)

    def test_agent_failure_tail_with_local_info_is_redacted(self):
        for tail in ("Error at /Users/someone/kideducation-maintain/x", "token ghp_" + "a" * 30):
            with self.subTest(tail=tail[:12]):
                self.fresh()
                self.runner.agent_code = 1
                self.runner.agent_tail = tail
                self.assert_blocked(lambda c: self.notes(c, "clean"), "已略去")
                state = (self.home / "kideducation-maintain/state.json").read_text()
                self.assertNotIn("/Users/someone", state)
                self.assertNotIn("ghp_", state)

    def test_agent_blocked_notes(self):
        self.assert_blocked(lambda c: self.notes(c, "blocked: doctor 失敗"), "doctor")


class LockAndStateTests(MaintainBase):
    def test_busy_lock_skips(self):
        lock = self.home / "kideducation-maintain/.lock"
        lock.mkdir()
        ck.write_json(lock / "owner.json", {"pid": os.getpid(), "started": NOW.isoformat()})
        self.runner.ps_command = "/usr/bin/python3 /x/control-kideducation maintain run --ref origin/main\n"
        code, out = self.call("maintain", "run")
        self.assertEqual((code, out["outcome"]), (0, "skip"))
        self.assertFalse(self.runner.ran("/fake/claude"))

    def test_reused_pid_is_not_a_busy_lock(self):
        lock = self.home / "kideducation-maintain/.lock"
        lock.mkdir()
        ck.write_json(lock / "owner.json", {"pid": os.getpid(), "started": NOW.isoformat()})
        self.runner.ps_command = "/Applications/Some.app/Contents/MacOS/Some\n"  # 重開機後被別的程序拿去用
        self.runner.agent = lambda c: self.notes(c, "clean")
        _, out = self.call("maintain", "run")
        self.assertEqual(out["outcome"], "clean", out)

    def test_stuck_run_is_reported_not_taken_over(self):
        lock = self.home / "kideducation-maintain/.lock"
        lock.mkdir()
        ck.write_json(lock / "owner.json", {"pid": 4242, "started": (NOW - datetime.timedelta(hours=5)).isoformat()})
        self.runner.ps_command = "/usr/bin/python3 /x/control-kideducation maintain run\n"
        code, out = self.call("maintain", "run")
        self.assertEqual(out["outcome"], "blocked", out)
        self.assertIn("卡住", out["reason"])
        self.assertNotEqual(code, 0)
        self.assertTrue(lock.exists(), "不搶卡住那一輪的鎖")
        self.assertFalse(self.runner.ran("/fake/claude"))
        self.assertFalse(self.runner.ran("sim", "shutdown"), "不碰它的模擬器")

    def test_stale_lock_is_reclaimed_and_released(self):
        lock = self.home / "kideducation-maintain/.lock"
        lock.mkdir()
        started = NOW - datetime.timedelta(hours=5)
        ck.write_json(lock / "owner.json", {"pid": 999999, "started": started.isoformat()})
        self.runner.agent = lambda c: self.notes(c, "clean")
        _, out = self.call("maintain", "run")
        self.assertEqual(out["outcome"], "clean", out)
        self.assertFalse(lock.exists(), "結束後釋放鎖")
        history = json.loads((self.home / "kideducation-maintain/state.json").read_text())["history"]
        self.assertEqual([h["outcome"] for h in history], ["blocked", "clean"], "上一輪沒跑完要補記一筆")
        self.assertIn("沒有跑完", history[0]["reason"])
        self.assertEqual(history[0]["date"], started.strftime("%Y-%m-%d"))
        self.assertTrue(any("沒有跑完" in " ".join(c) for c in self.runner.ran("osascript")), "要通知")

    def test_termination_signal_is_recorded_and_lock_released(self):
        before = signal.getsignal(signal.SIGTERM)
        self.runner.agent = lambda c: signal.raise_signal(signal.SIGTERM)
        code, out = self.call("maintain", "run")
        self.assertEqual(out["outcome"], "blocked", out)
        self.assertIn("被系統中斷", out["reason"])
        self.assertNotEqual(code, 0)
        self.assertFalse((self.home / "kideducation-maintain/.lock").exists(), "被中斷也要釋放鎖")
        self.assertTrue(self.runner.ran("sim", "shutdown"), "被中斷也要關模擬器")
        self.assertEqual(signal.getsignal(signal.SIGTERM), before, "結束後還原訊號處理")

    def test_corrupted_lock_is_reclaimed(self):
        for content in ("not json", json.dumps({"pid": "x", "started": "yesterday"})):
            with self.subTest(content=content[:8]):
                self.fresh()
                lock = self.home / "kideducation-maintain/.lock"
                lock.mkdir()
                (lock / "owner.json").write_text(content)
                self.runner.agent = lambda c: self.notes(c, "clean")
                _, out = self.call("maintain", "run")
                self.assertEqual(out["outcome"], "clean", out)
                history = json.loads((self.home / "kideducation-maintain/state.json").read_text())["history"]
                self.assertIn("時間不明", history[0]["reason"])

    def test_consecutive_blocked_is_counted_and_flagged(self):
        self.runner.agent_code = 1
        for day in range(3):
            _, out = self.call("maintain", "run")
        self.assertEqual(out["consecutive_blocked"], 3)
        notify = self.runner.ran("osascript")[-1]
        self.assertIn("連續 3 天", " ".join(notify))
        self.runner.agent_code = 0
        self.runner.agent = lambda c: self.notes(c, "clean")
        _, out = self.call("maintain", "run")
        self.assertEqual(out["consecutive_blocked"], 0)

    def test_status_reports_history(self):
        self.runner.agent = lambda c: self.notes(c, "clean")
        self.call("maintain", "run")
        self.ctx.repo = self.checkout
        code, out = self.call("maintain", "status")
        self.assertEqual(code, 0)
        self.assertFalse(out["installed"])
        self.assertEqual(out["recent"][-1]["outcome"], "clean")


class BootstrapTests(unittest.TestCase):
    """真的跑 maintain/run-daily.sh：只看鎖的判斷（git 換成一定失敗的假程式，通知換成 /usr/bin/true）。"""

    SCRIPT = Path(__file__).resolve().parents[1] / "maintain" / "run-daily.sh"

    def setUp(self):
        # 一個命令列看起來像每日維護的程序（bash 的 exec -a 改掉 argv[0]）
        self.maintain = subprocess.Popen(["/bin/bash", "-c", 'exec -a "python3 control-kideducation maintain run" sleep 60'])
        time.sleep(0.3)

    def tearDown(self):
        self.maintain.kill()
        self.maintain.wait()

    def run_bootstrap(self, lock_age_seconds, pid=None):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            lock = home / "kideducation-maintain/.lock"
            lock.mkdir(parents=True)
            owner = lock / "owner.json"
            owner.write_text(json.dumps({"pid": pid or self.maintain.pid, "started": "x"}))
            then = time.time() - lock_age_seconds
            os.utime(owner, (then, then))
            fake_bin = home / "fake-bin"
            fake_bin.mkdir()
            (fake_bin / "git").write_text("#!/bin/sh\nexit 1\n")
            (fake_bin / "git").chmod(0o755)
            env = {
                "HOME": str(home),
                "PATH": f"{fake_bin}:/usr/bin:/bin",
                "KIDEDUCATION_OSASCRIPT": "/usr/bin/true",
                "KIDEDUCATION_CAFFEINATED": "1",
                "KIDEDUCATION_PMSET": "/usr/bin/true",
            }
            return subprocess.run(["/bin/bash", str(self.SCRIPT)], env=env, capture_output=True, text=True, timeout=60)

    def test_recent_lock_of_a_running_maintain_skips(self):
        p = self.run_bootstrap(60)
        self.assertEqual(p.returncode, 0, p.stderr)
        self.assertIn("skip", p.stdout)

    def test_stuck_maintain_is_reported_without_touching_the_clone(self):
        p = self.run_bootstrap(4 * 3600)
        self.assertEqual(p.returncode, 5, p.stdout + p.stderr)
        self.assertIn("卡住", p.stderr)
        self.assertNotIn("git clone", p.stderr)

    def test_pid_reused_by_another_program_is_not_trusted(self):
        p = self.run_bootstrap(60, pid=os.getpid())  # 活著，但命令列不是每日維護
        self.assertEqual(p.returncode, 5, p.stdout + p.stderr)
        self.assertIn("git clone", p.stderr, "照常往下（這裡 git 是假的，所以失敗在 clone）")
        self.assertNotIn("skip", p.stdout)

    def test_reexecs_under_caffeinate_is(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            fake_bin = home / "fake-bin"
            fake_bin.mkdir()
            seen = home / "caffeinate-args.txt"
            caff = fake_bin / "caffeinate"
            caff.write_text(f'#!/bin/sh\nprintf "%s\\n" "$@" > "{seen}"\nexit 0\n')
            caff.chmod(0o755)
            env = {"HOME": str(home), "PATH": "/usr/bin:/bin", "KIDEDUCATION_CAFFEINATE": str(caff)}
            p = subprocess.run(["/bin/bash", str(self.SCRIPT)], env=env, capture_output=True, text=True, timeout=30)
            self.assertEqual(p.returncode, 0, p.stderr)
            args = seen.read_text().splitlines()
            self.assertEqual(args[:2], ["-is", "/bin/bash"])

    def test_battery_clamshell_darkwake_skips_before_git(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            fake_bin = home / "fake-bin"
            fake_bin.mkdir()
            git_called = home / "git-called"
            (fake_bin / "git").write_text(f'#!/bin/sh\ntouch "{git_called}"\nexit 1\n')
            (fake_bin / "git").chmod(0o755)
            pmset = fake_bin / "pmset"
            pmset.write_text("#!/bin/sh\necho \"Now drawing from 'Battery Power'\"\n")
            pmset.chmod(0o755)
            ioreg = fake_bin / "ioreg"
            ioreg.write_text('#!/bin/sh\necho \'"AppleClamshellState" = Yes\'\necho \'"AppleClamshellCausesSleep" = Yes\'\n')
            ioreg.chmod(0o755)
            env = {
                "HOME": str(home),
                "PATH": f"{fake_bin}:/usr/bin:/bin",
                "KIDEDUCATION_OSASCRIPT": "/usr/bin/true",
                "KIDEDUCATION_CAFFEINATED": "1",
                "KIDEDUCATION_PMSET": str(pmset),
                "KIDEDUCATION_IOREG": str(ioreg),
            }
            p = subprocess.run(["/bin/bash", str(self.SCRIPT)], env=env, capture_output=True, text=True, timeout=30)
            self.assertEqual(p.returncode, 0, p.stderr)
            self.assertIn("skip", p.stdout)
            self.assertFalse(git_called.exists(), "電池闔蓋 DarkWake 應在動 git 之前就 skip")

    def test_partial_non_git_clone_dir_is_cleaned_before_reclone(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            broken = home / "kideducation-maintain" / "project-kid-education"
            broken.mkdir(parents=True)
            (broken / "half-cloned-file").write_text("interrupted")
            fake_bin = home / "fake-bin"
            fake_bin.mkdir()
            clone_target_existed = home / "existed"
            (fake_bin / "git").write_text(
                f'#!/bin/sh\nif [ -e "{broken}" ]; then touch "{clone_target_existed}"; fi\nexit 1\n'
            )
            (fake_bin / "git").chmod(0o755)
            env = {
                "HOME": str(home),
                "PATH": f"{fake_bin}:/usr/bin:/bin",
                "KIDEDUCATION_OSASCRIPT": "/usr/bin/true",
                "KIDEDUCATION_CAFFEINATED": "1",
                "KIDEDUCATION_PMSET": "/usr/bin/true",
            }
            p = subprocess.run(["/bin/bash", str(self.SCRIPT)], env=env, capture_output=True, text=True, timeout=30)
            self.assertEqual(p.returncode, 5)
            self.assertFalse(clone_target_existed.exists(), "上次斷線留下的殘缺非 .git 資料夾應先清掉再重 clone")


class CloneGuardTests(MaintainBase):
    """從專用 clone 執行的 control-kideducation，不看環境變數也一律受限（agent 改不掉位置）。"""

    def test_clone_refuses_dangerous_commands_without_env(self):
        for argv in (["evidence", "publish", "--pr", "1", "--run", "20260930-031700-abcdef0", "--dry-run"],
                     ["maintain", "install", "--dry-run"], ["maintain", "uninstall", "--dry-run"], ["maintain", "status"],
                     ["doctor"], ["--sim", "KidEducation-Verify", "doctor"]):
            with self.subTest(argv=" ".join(argv)):
                with mock.patch.dict(os.environ):
                    os.environ.pop("KIDEDUCATION_MAINTAIN_AGENT", None)
                    os.environ.pop("KIDEDUCATION_SIM", None)
                    code, out = self.call(*argv)
                self.assertEqual(code, ck.EXIT_REFUSED, out)

    def test_clone_allows_maintain_run_and_maintain_sim(self):
        self.runner.agent = lambda c: self.notes(c, "clean")
        code, out = self.call("maintain", "run")
        self.assertEqual((code, out["outcome"]), (0, "clean"))
        code, out = self.call("--sim", "KidEducation-Maintain", "run", "new", "--feature", "map", "--entry", "app-launch")
        self.assertNotEqual(code, ck.EXIT_REFUSED, out)


class SettingsTests(unittest.TestCase):
    """無頭 agent 的權限：git 只給 status／add（skill 文件）／commit -m；control-kideducation 只給需要的子命令。"""

    def setUp(self):
        self.rules = json.loads((CLI.parent / "maintain" / "maintain-settings.json").read_text())["permissions"]

    def test_no_git_command_that_can_read_outside_files(self):
        self.assertFalse([r for r in self.rules["allow"] if "python" in r or "unittest" in r],
                         "agent 不能跑 python（unittest 加參數就能執行任意檔案）")
        git_rules = [r for r in self.rules["allow"] if r.startswith("Bash(git")]
        self.assertEqual(git_rules, ["Bash(git status:*)"], "agent 只提案，不 add／commit")

    def test_cli_is_allowed_per_subcommand_only(self):
        cli_rules = [r for r in self.rules["allow"] if "control-kideducation" in r]
        self.assertNotIn("Bash(.claude/skills/verify-kideducation/control-kideducation:*)", cli_rules)
        for rule in cli_rules:
            self.assertNotRegex(rule, r"control-kideducation (maintain|evidence publish|--sim)")
        self.assertIn("Bash(.claude/skills/verify-kideducation/control-kideducation doctor:*)", cli_rules)

    def test_edit_only_docs(self):
        # Claude Code 只看 Edit(…) 規則（涵蓋所有編輯工具，含 Write）；Write(…) 規則會被忽略
        self.assertFalse([r for r in self.rules["allow"] + self.rules["deny"] if r.startswith("Write(")])
        edits = [r for r in self.rules["allow"] if r.startswith("Edit(")]
        self.assertEqual(edits, ["Edit(./.verify/**)"], "agent 只寫 .verify/（run notes 與提案）")


class AgentModeTests(MaintainBase):
    """agent 的環境（KIDEDUCATION_MAINTAIN_AGENT=1）裡，CLI 自己擋下危險命令，不只靠權限規則。"""

    def test_agent_mode_refuses_dangerous_commands(self):
        env = {"KIDEDUCATION_MAINTAIN_AGENT": "1", "KIDEDUCATION_SIM": "KidEducation-Maintain"}
        for argv in (["evidence", "publish", "--pr", "1", "--run", "20260930-031700-abcdef0"],
                     ["evidence", "publish", "--pr", "1", "--run", "20260930-031700-abcdef0", "--dry-run"],
                     ["maintain", "status"], ["maintain", "install", "--dry-run"],
                     ["--sim", "KidEducation-Verify", "doctor"]):
            with self.subTest(argv=" ".join(argv)):
                with mock.patch.dict(os.environ, env):
                    code, out = self.call(*argv)
                self.assertEqual(code, ck.EXIT_REFUSED, out)


if __name__ == "__main__":
    unittest.main()

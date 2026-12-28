# AGENTS.md

Guidance for AI agents (and the people steering them) contributing to this repository. Read this before opening an issue or pull request. Human contributors are welcome to follow it too.

## What this project is

`unifi-common` makes UniFi OS 4.x gateways run the scripts in `/data/on_boot.d` at every boot. It is a systemd unit (`udm-boot.service`), an installer (`remote_install.sh`), an offline installer (`manual-install/install.sh`), and a few example boot scripts (`examples/`).

Most users install it by pasting one `curl ... | /bin/bash` line from the README over SSH. They are not shell experts. Every addon in [unifi-common-addons](https://github.com/unifi-utilities/unifi-common-addons), and many users' own scripts, depend on it behaving exactly as it does today. Judge every change from their point of view.

## A person has to be involved

We accept AI-assisted work. We don't review work that no person has read. If you are an agent:

- **Stop before you submit.** Don't open an issue or PR, or post a comment or review, on your own. Prepare the branch and a draft, then hand both to the person you are working for. Submit only after they have read the whole diff or draft and told you to go ahead. A request to "fix this and open a PR" made before they saw the result doesn't count.
- **Identify yourself.** Start the body of every AI-assisted issue and PR with this line:

  ```text
  AI-assisted: <tool and model> | Read by a person: <yes/no> | Run on a gateway: <yes/no>
  ```

  Start comments you write with `AI-assisted: <tool and model>`.

- **Don't answer for the person.** Write "yes" or tick a template box only if it really happened: they told you they read it, or one of you ran it. If you don't know, the answer is "no".
- **Use the template.** `gh pr create --body` and the API skip it, so copy in `.github/PULL_REQUEST_TEMPLATE.md` and fill it out, including the AI box and how you used the tool. For issues, use the headings from the matching form in `.github/ISSUE_TEMPLATE/`.
- **Let the person explain why.** They should say in their own words what problem they hit and why this change fixes it. They also need to understand the change well enough to answer review comments. Don't post generated replies they haven't read.
- **Non-maintainers may have only one AI-assisted PR open at a time.**
- **Never approve or merge your own PR.**

If nobody has read the code, don't open a PR. Open an issue that describes the problem instead: what happened, what you expected, the gateway model and UniFi OS version, and the output of `journalctl -u udm-boot` with anything private removed. That is more useful to us than unread code. Report only problems someone has actually hit or reproduced, not ones guessed from reading the code.

PRs that no person has read will be closed without review.

## Scope

**In scope:**

- The boot unit, the installers, and the list of supported gateway models
- The examples in `examples/`
- Docs, templates, and CI for the above

**Out of scope:**

- Addons. They belong in [unifi-common-addons](https://github.com/unifi-utilities/unifi-common-addons).
- UniFi OS before 4.x. Old scripts live in [unifios-utilities-archived](https://github.com/unifi-utilities/unifios-utilities-archived).
- Anything that adds setup steps for users, such as config files or extra tools to install

If you are unsure whether something is in scope, open an issue and ask before writing code.

## The boot contract

Addons and users' scripts rely on these. Don't change any of them without an agreed issue.

- The unit is named `udm-boot.service` and runs once, after `network-online.target`.
- It creates `/data/on_boot.d` if it is missing.
- It handles the files directly in `/data/on_boot.d` (not subfolders), following symlinks, in sorted name order.
- An executable file is run. A non-executable file ending in `.sh` is sourced with `sh`. Anything else is skipped.
- Each file runs in its own `sh -c`, so a failing script doesn't stop the ones after it (unless it exits with status 255, which stops `xargs`).
- These install commands keep working: the README's `remote_install.sh` from `HEAD`, `remote_install.sh <commit or tag>` to install from a commit or release, and the redirect in `on-boot-script-2.x/remote_install.sh` for users following old guides.

## Rules for pull requests

1. **One change per PR.** One bug fix, one new model, or one example. We will send large PRs back to be split, not reviewed.
2. **Keep it small.** Prefer the smallest change that fixes the problem. Do not refactor, rename, reformat, or "modernize" code you didn't need to touch.
3. **No new tools, languages, or dependencies without asking first.** Don't add new CI jobs, linters, or package manifests without an issue where a maintainer has agreed.
4. **No style-only churn.** Do not mix formatting changes into behavior changes.
5. **Don't change user-facing behavior silently.** If a change makes a previously working install or boot behave differently, say so plainly in the PR description.
6. **Agree on it first.** A small bug fix or a new gateway model can go straight to a PR. Anything bigger needs an issue where a maintainer has agreed. Link the issue if there is one (`Fixes #123`), but don't open one only to have something to link.
7. **Use conventional commit titles**, such as `fix: ...`, `feat: ...`, `docs: ...`, `ci: ...`.
8. **Don't add a CHANGELOG or bump a version.** Maintainers publish releases with the Release workflow, and release notes are generated from PR titles (`.github/release.yml`), so write a clear PR title.
9. **Look for existing work.** Search open and closed issues and PRs first. Don't open a second PR for the same change, or bring back a declined idea unless you have new information.

## Adding a gateway model

- Use the exact string `ubnt-device-info model` prints on the device.
- Add it to both the `udm_model` function and the supported-model `case` in `remote_install.sh`, keeping both in alphabetical order.
- Say in the PR which device and firmware version you ran the installer on, and paste the `ubnt-device-info model` output.

## Writing the scripts

- Match the shebang of the file you are editing. `remote_install.sh` is piped into `/bin/bash` by users but declares `sh`, so keep it POSIX `sh`.
- The unit's `ExecStart` runs under `bash -c` and its inner command under `sh -c`. Keep the inner part POSIX `sh`.
- Use only the tools UniFi OS ships (`curl`, `systemctl`, `ubnt-device-info`, and coreutils). Don't assume anything else is installed.
- Match the indentation of the file you are editing.
- The code must pass ShellCheck with no new warnings.

## Safety rules

- **Fail closed.** If a download or check fails, stop with a clear error and a non-zero exit. Never install or enable a unit you didn't fully download.
- **Don't touch files you didn't create.** The installer may replace `udm-boot.service` and its enable symlink. It must never delete, move, or change anything in `/data/on_boot.d`.
- **Don't run the scripts differently.** Changes to ordering, the executable check, sourcing, timeouts, or failure handling change every addon's behavior.
- **Examples run as root at boot.** Keep them idempotent, and don't add examples that open access to the gateway (keys, firewall changes) without saying so at the top of the file.

## Output for users

- Messages should say what happened and what to do next, in plain words.
- Any command printed for users to copy must work when pasted as-is: quote paths and values.
- Keep output short. Don't add banners, emoji, promotional links, or extra links without maintainer agreement.

## Testing

There is no automated test suite, and please don't add one just to tick the tests box in the PR template. Leave it unticked and test changes by hand:

- Run ShellCheck on changed scripts.
- For changes to `udm-boot.service`, run `systemd-analyze verify udm-boot.service`, then install it on a gateway and check `journalctl -u udm-boot` after a reboot. Use test scripts in `/data/on_boot.d` that cover an executable script, a non-executable `.sh`, a file that should be skipped, and one that fails.
- For installer changes, run the installer on a gateway from your fork's branch, both fresh and over an existing install.

## Being honest about testing

- Never claim a gateway model or firmware works if you didn't run it there.
- In the PR description, say exactly what you ran (ShellCheck, the gateway model and UniFi OS version, whether you rebooted) and what you didn't.
- If CI hasn't run yet (fork workflows need maintainer approval), say so rather than reporting it as passing.

## Before you open a PR

- [ ] A person has read the whole diff, can explain it, and said to submit it
- [ ] The PR body starts with the `AI-assisted:` line, if AI was used, and includes the filled-out template
- [ ] It's in scope, it's one change, and nobody has already proposed it
- [ ] There's an agreed issue and the PR links it, unless it's a small bug fix or a new model
- [ ] The boot contract and install commands are unchanged, unless agreed
- [ ] No new tools, languages, or dependencies, unless agreed
- [ ] ShellCheck shows no new warnings, and the change was run on a gateway
- [ ] The PR description says what changed, why, how it was tested, what wasn't, and how AI was used

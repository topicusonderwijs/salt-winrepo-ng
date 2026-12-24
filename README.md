salt-winrepo-ng
===============

Salt Windows Software Package Manager Repo.

Documentation
-------------

Official Salt documentation provides a getting started guide.

<http://docs.saltstack.com/en/latest/topics/windows/windows-package-manager.html>

Contributing
-------------

Before submitting new or edits to existing sls files. Please deploy them to
your salt master and then run `salt windows-minion-client pkg.refresh_db`
against a minion on 2016.11 or newer. Ensure no errors are reported.

pre-commit
----------

[pre-commit](https://pre-commit.com/) is configured for this repository, which
you may use to ease the steps involved in submitting your changes.
First install  the `pre-commit` package manager using the appropriate
[method](https://pre-commit.com/#installation), then run `pre-commit install`
and now `pre-commit` will run automatically on each `git commit`.

```bash
git clone --origin upstream https://github.com/saltstack/salt-winrepo-ng.git
cd salt-winrepo-ng
pre-commit install
```
Deploying updated packages
----------
To deploy changes done in the WinRepo-NG, the following steps should be taken.
On the salt master the following command should be executed:
```bash
salt-run winrepo.update_git_repos
```
Afterwards the next command should be run, to update the packages on all Windows Minions
```bash
salt -G@kernel:Windows' pkg.refresh_db
```

XCP-ng Windows Guest Tools
--------------------------

The `xcp-ng-tools` package is used by
[xcp-wintools-formula](https://github.com/topicusonderwijs/xcp-wintools-formula).
It verifies the sha256 of the release zip and never reboots. The install log is
`C:\Windows\Temp\xcp-ng-tools-install.log`.

| I want to | Where |
|---|---|
| Add a release | `xcp-ng-tools/init.sls` (version, tag, sha256) |
| Choose the version per host | `xcp-wintools:version` in pillar |
| Apply the 9.2.351 hotfix (hosts on 9.2.350) | `xcp-wintools:apply_hotfix` in pillar |
| Use a mirror | `xcp-wintools:base_url` in pillar |
| Allow reboot and legacy driver removal | `xcp-wintools:allow_reboot` in pillar |

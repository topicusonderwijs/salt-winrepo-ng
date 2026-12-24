salt-winrepo-ng
===============

Topicus Education package definitions for the Salt Windows Software Package
Manager ([winrepo](https://docs.saltproject.io/en/latest/topics/windows/windows-package-manager.html)).

Packages
--------

| Package | Version updates | Used by |
|---|---|---|
| `alloy` | Renovate | [grafana-alloy-formula](https://github.com/topicusonderwijs/grafana-alloy-formula) |
| `salt-minion` | Renovate, per major version | |
| `xcp-ng-tools` | Manual: add version, tag and sha256 | [xcp-wintools-formula](https://github.com/topicusonderwijs/xcp-wintools-formula) |

`xcp-ng-tools`
--------------

- Verifies the sha256 of the release zip before installing, never reboots.
- Optional arguments via `extra_install_flags`: a mirror base URL and
  `-ApplyHotfix`.
- A host on 9.2.350 is only upgraded with `-ApplyHotfix` (9.2.351 patch).
- Install log: `C:\Windows\Temp\xcp-ng-tools-install.log`.

Where to change what
--------------------

| I want to | Where |
|---|---|
| Add an XCP-ng tools version | `xcp-ng-tools/init.sls` here, then `xcp-wintools:version` |
| Add an Alloy version | `alloy/init.sls` here, then `grafana_alloy:pkg:version` |
| Choose the version per host | Pillar in `previder-pillar`, not this repo |
| Apply the 9.2.351 hotfix | `xcp-wintools:apply_hotfix` in host pillar |
| Allow reboot and legacy driver removal | `xcp-wintools:allow_reboot` in pillar |

References
----------

- The Salt master loads this repo through `winrepo_remotes_ng` in
  [previder-pillar](https://github.com/topicusonderwijs/previder-pillar)
  (`topicus_education/pdc/infra/core/prod`).
- Runbook for Alloy upgrades: `runbooks/salt/windows_alloy_update.md` in the
  team infra handbook.

Deploying changes
-----------------

After merging, refresh the repository on the Salt master:

```bash
salt-run winrepo.update_git_repos
```

Then refresh the package database on the Windows minions and check that no
errors are reported:

```bash
salt -G 'kernel:Windows' pkg.refresh_db
```

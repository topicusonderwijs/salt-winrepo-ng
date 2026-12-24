# Software Definition File for the XCP-ng Windows Guest Tools

# Uses the following associated scripts
# - install.cmd
# - install.ps1
# - remove.cmd
# - remove.ps1

# Add new releases at the top, with the sha256 of the x64 release zip.
{% load_yaml as versions -%}
- version: '9.2.445.0'
  tag: 'v9.2.445'
  sha256: 'cde4e46ac75e05fe48bd8f41f74259c3fe9cdc117aa8d9dcdf6e6e8b493b6be4'
{% endload -%}

xcp-ng-tools:
{% for release in versions %}
  '{{ release.version }}':
    full_name: 'XCP-ng Windows Guest Tools'
    installer: 'salt://win/repo-ng/salt-winrepo-ng/_/xcp-ng-tools/install.cmd'
    install_flags: '{{ release.version }} {{ release.tag }} {{ release.sha256 }}'
    uninstaller: 'salt://win/repo-ng/salt-winrepo-ng/_/xcp-ng-tools/remove.cmd'
    cache_dir: True
{% endfor %}

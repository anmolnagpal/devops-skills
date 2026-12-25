# clouddrove Ansible roles

Source: `gh repo list clouddrove` and the Galaxy API, checked 2026-12-11. Re-check tags
before pinning; this list says which roles exist, not which version to use.

## Install from GitHub tags, not Galaxy

The `clouddrove` Galaxy namespace holds two generations of the same roles: an older set
named `ansible_role_<name>` (last published 2023) and a newer set named `<name>`
(published 2026-03-20). Several roles exist in only one set (`common`, `user`, `keys`,
`wireguard` have no new-generation entry), and some Galaxy versions lag the GitHub tags
(`ansible-role-common` is 1.0.8 on GitHub, 1.0.7 on Galaxy). The GitHub repository and
its tags are the source of truth, so install with `src: https://github.com/clouddrove/ansible-role-<name>.git`,
`scm: git`, `version: <tag>`.

## OS support

Most roles declare Ubuntu `focal`, `jammy` and `noble` and Debian `bullseye`/`bookworm`
in `meta/main.yml`, with `min_ansible_version: "2.16"`. A newer Ubuntu release is not
declared. On a newer OS: run the role in `--check --diff` against the host first, and if
it fails, open a pull request on the role repo (add the platform, fix the task) rather
than copying the role into the project.

Several role repos still run their Galaxy release workflow on `ubuntu-18.04` runners,
which GitHub no longer offers, so a new tag may not reach Galaxy at all. One more reason
to install from GitHub.

## Roles by job

| Job | Repo | Notes |
|---|---|---|
| Base packages, shell, NRPE | `ansible-role-common` | First role on any new host |
| Users and SSH keys | `ansible-role-user`, `ansible-role-keys` | Use instead of hand-written `user`/`authorized_key` tasks |
| SSH login alerts to Slack | `ansible-role-slack-ssh-notifier` | Cheap audit trail for hosts people SSH into |
| VPN | `ansible-role-wireguard` | Ubuntu only |
| Docker engine | `ansible-role-docker` | Not needed on a k3s node (k3s ships containerd) |
| Nginx, PHP, MySQL, Redis (host) | `ansible-role-nginx`, `-php`, `-mysql`, `-redis` | |
| TLS via certbot | `ansible-role-certbot` | |
| AWS EFS mount, Inspector agent | `ansible-role-mount-efs`, `ansible-role-aws-inspector-agent` | |
| SFTP backed by S3 | `ansible-role-s3-sftp` | |
| Mongo cluster | `ansible-role-mongo-cluster` | |
| Jenkins agent | `ansible-role-jenkins-agent` | |
| Apps in Docker | `ansible-role-docker-*` (caddy, nginx, redis, jenkins, metabase, superset, pritunl, elasticsearch, elastichq, php) | Plus matching `*-node-exporter` roles |
| FTP | `ansible-role-vsftpd` | |
| Solr | `ansible-role-solr` | |
| Redash | `ansible-role-redash` | |

## Not covered by a clouddrove role

| Job | Use |
|---|---|
| k3s server or agent | `k3s-io/k3s-ansible` collection (`k3s.orchestration`), installed from its GitHub tag. It is not published on Galaxy. Pin `k3s_version` in `group_vars` to a release checked on `k3s-io/k3s` |
| GitHub Actions self-hosted runner | Write a small local role: download the release tarball with `get_url` plus `checksum`, register with a short-lived registration token passed at run time (`no_log: true`), install as a systemd service under a dedicated user |
| Anything else | Search `clouddrove` first, then the upstream project's own role or collection, then a local role with Molecule |

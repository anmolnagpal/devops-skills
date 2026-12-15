Fixture: the play pulls in a local role with `include_role` and `tasks_from`, then renders
a proxy template that reads `app_port`, which is defined only in that role's defaults.
`include_role` keeps role defaults private unless `public: true` is set, so the proxy task
fails on an undefined variable (ANS-VAR-001). The role also changes on every run: the env
template embeds `ansible_date_time` and the marker uses `state: touch` without preserve
(ANS-IDEM-003, one finding). Everything else is clean: no third-party roles, a Molecule
scenario with an idempotence step, lint and syntax check on pull requests, apply behind
an approval environment.
ANS-VER-002 must not fire: the local role installs one app, and creating its system user is
one step of that, not a user-management role.

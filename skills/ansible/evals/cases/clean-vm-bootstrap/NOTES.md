Fixture: the same VM done right. Pinned clouddrove roles and k3s collection from git
tags, versions in group_vars, a local runner role with checksum, no_log and a Molecule
idempotence step, lint on PR and apply on main behind an approval environment.
Version strings are fixture values; real ones are checked at write time.

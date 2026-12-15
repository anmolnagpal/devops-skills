Fixture: the same host done right. `app_port` is read by the role and by the play, so it
lives in `group_vars`; the role defaults keep only values the role alone reads. The env
template has no run-time value and the marker preserves its times, so a second run
reports `changed=0`. Nothing may fire.

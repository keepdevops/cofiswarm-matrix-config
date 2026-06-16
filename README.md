# cofiswarm-matrix-config

Cofiswarm component: `matrix-config`.

- Layout: [REPO-STANDARD-LAYOUT](https://github.com/keepdevops/cofiswarmdev/blob/main/docs/REPO-STANDARD-LAYOUT.md)
- Migration: [MIGRATION-SPRINTS](https://github.com/keepdevops/cofiswarmdev/blob/main/docs/MIGRATION-SPRINTS.md)

## FHS paths

| Path | Purpose |
|------|---------|
| `/etc/cofiswarm/matrix-config/` | config |
| `/var/lib/cofiswarm/matrix-config/` | state |
| `/var/log/cofiswarm/matrix-config/` | logs |

## Test

```bash
./test/scripts/assert-layout.sh matrix-config
```

# Scoop manifest

`agentdisk.json` installs the Windows archive of the latest release. The version and hash match
the v0.4.1 release `SHA256SUMS.txt`.

Install straight from this repository:

```powershell
scoop install https://raw.githubusercontent.com/laaielichter/Agentdisk/main/packaging/scoop/agentdisk.json
```

`scoop checkup` / `scoop update` uses the `checkver` and `autoupdate` fields for later releases.

## New release

Run `scripts/update-packages.sh <version>`. It fills `version`, `url`, `hash` and `extract_dir`
from the release `SHA256SUMS.txt`.

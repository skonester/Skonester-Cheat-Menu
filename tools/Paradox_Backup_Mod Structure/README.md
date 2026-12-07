# CK3 mod upload backups

## Start here (the only steps you need)

1. Double-click **Back up all mods.cmd**.
2. Open the newest folder in `runs`, then its `zips` folder.
3. Upload `modname.zip` to Paradox Mods **exactly as it is**. Don't unzip or re-zip it.

That's it. The script rebuilds itself if the source changed, refuses to produce a
ZIP that would upload but not load, and never touches your installed mods.

**Do not** make the upload ZIP by hand (right-click the mod folder → *Send to →
Compressed folder*, 7-Zip "Add to archive", etc.). Zipping the folder itself puts
everything one directory down (`modname/common/...`). Paradox Mods accepts that and
the mod even appears in the playlist, **but none of its content loads**. That is the
bug this tool fixes. If you ever must zip by hand, open the mod folder, select
everything *inside* it, and zip that.

**Fixing a bad upload:** run the backup and upload the new ZIP as a new version.
Subscribers get the fix when the launcher downloads it.

If a mod shows `FAILED: UPLOAD LAYOUT CHECK FAILED`, read the message: either the mod
folder is nested (`mod/X/X/descriptor.mod`: move the contents up one level) or a
launcher `.mod` file was copied inside the mod folder (move it out, beside the folder).

---

## Details

This is a native V project (**backup_mods.v** → **backup_mods.exe**). Rebuilding needs
the V compiler; running only needs the executable. **Back up all mods.cmd** rebuilds
automatically when `backup_mods.v` or `v.mod` is newer than the exe, and stops without
backing anything up if that build fails. **Build V executable.cmd** is optional and
safe to click at any time.

`backup_settings.json` points to the installed CK3 mod directory, even when this tool
is moved. An empty `output_dir` puts new backups under `runs` beside the executable.
Edit the settings if the game data or output location changes.

Each run creates a separate dated folder under `runs`. Upload the ZIP for the mod
you are updating from that run's `zips` folder. The ZIP root **is** the mod root:

```text
descriptor.mod
thumbnail.png        (if the mod has one)
common/
events/
localization/
...all other files from that mod folder...
```

There is no enclosing `modname/` folder and no outer `modname.mod` inside the ZIP.
This matters: when someone subscribes on Paradox Mods, the launcher writes its own
`pdx_<id>.mod` with `archive="...zip"` and mounts the ZIP itself as the mod folder.
If the content sat one directory down, the mod would show up in the playlist (its
name and version come from the Paradox Mods page) but nothing would load.

The internal `descriptor.mod` must not contain `path=` or `archive=`; the backup
prints a NOTE for any mod whose internal descriptor does.

Each run also writes `launchers/modname.mod`, a portable external descriptor with
`path="mod/modname"`, for manual installs. The original external launcher files are
saved in `original_launchers` for restoring the exact machine-specific originals.
Internal descriptors, mod content, versions, names, and existing IDs are preserved.
A launcher is generated from the internal descriptor if the external file is missing.
Missing internal descriptors are reported as failures for manual review.

Installed mods are never modified. Existing backups are never overwritten.
All source files, including tools and documentation, are included. Downloaded
`pdx_` and `ugc_` subscriptions and folders with no mod descriptor are skipped.

Every completed ZIP is read back in chunks and each file's SHA-256 is compared with
the source. `manifest.json` records the results, archive hashes, warnings, and skipped
folders. `summary.txt` gives a readable list of completed ZIPs and failures.
An unsuccessful ZIP keeps a `.partial` suffix and must not be uploaded.

From PowerShell in this directory:

```powershell
.\backup_mods.exe                         # Back up all local mods
.\backup_mods.exe --mod mod1              # One mod (folder name mod1)
.\backup_mods.exe --mod mod1 --mod pietyarmy
.\backup_mods.exe --mod "Unfrocked Mistress"
.\backup_mods.exe --list                  # Show the local mod folders
.\backup_mods.exe --help
```

Use folder names with `--mod`, and quote names containing spaces. Optional
`--mods-dir` and `--output-dir` arguments select different source/output folders.
Keep output outside the installed `mod` directory to avoid packaging backups.

To rebuild by hand, double-click **Build V executable.cmd** or run:

```powershell
v -prod -o backup_mods.exe .
```

The executable is built with V 0.5.2 on Windows and uses V's bundled ZIP and SHA-256
libraries. No additional packages are needed. Only rebuilding requires the V compiler.
Linked directories are skipped; linked files inside a mod are reported for manual review.

`v.mod` defines the V project.

For manual installation, extract the ZIP into a new folder `mod/modname/` in the
game's Documents directory, then copy `launchers/modname.mod` next to that folder.

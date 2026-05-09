# EchoMail compat fork — notes

This fork exists to expose only the `speech-swift` subset that the EchoMail
iOS app consumes, with a `Package.swift` that resolves cleanly alongside
`mlx-swift-examples 2.29.x` (which transitively pins
`swift-transformers 1.0.0..<1.1.0`).

## Branches

- **`main`** — tracks upstream `soniqo/speech-swift` `main`. **Do not commit
  EchoMail-specific changes here.** Pull from upstream periodically; this is
  the source of truth for "what's new upstream."
- **`echomail-compat`** — long-lived branch with the trimmed `Package.swift`
  and this notes file. EchoMail's Xcode project pins this branch via SPM.

## Keeping `echomail-compat` current

```bash
# 1. Update main from upstream
git checkout main
git pull origin main           # origin = your fork
git fetch upstream             # add: git remote add upstream https://github.com/soniqo/speech-swift
git merge upstream/main
git push origin main

# 2. Rebase echomail-compat onto the new main
git checkout echomail-compat
git rebase main
# Resolve Package.swift conflicts in favour of the trimmed manifest, keeping
# any new targets you actually want to expose. FORK_NOTES.md and the
# trimmed Package.swift are the only things that should ever conflict.
git push --force-with-lease origin echomail-compat
# (force-with-lease is safe here because echomail-compat is a single-purpose
# rebase branch — but coordinate with anyone else pinning it.)
```

If upstream renames or deletes a source folder, SPM will print "found
unhandled source files" warnings for it on this branch. Harmless. To silence,
either delete the folder from this branch (Level 2 trim) or add an
`exclude:` entry to a placeholder target — both make future merges noisier,
so prefer to live with the warnings.

## Adding a model back

1. **Re-declare the target.** Copy the `.target(name: "X", ...)` block from
   upstream's `Package.swift` (look at `main` of this fork, or
   `soniqo/speech-swift`). Add a matching `.library(name: "X", targets: ["X"])`.
2. **Re-declare any external deps** the target imports. If the target uses
   MLX, that means re-adding `.package(url: ".../mlx-swift", ...)` — and
   you'll need to loosen its range the same way `swift-transformers` is
   loosened here (currently EchoMail's `mlx-swift-examples 2.29.x` pins
   `mlx-swift 0.29.x`, so use `"0.29.0"..<"1.0.0"`).
3. **Verify.** `swift build` in this directory; then in EchoMail, refresh
   SPM packages and link the new product.

## Why a fork (vs. local-path package)

- **Reproducible builds** — anyone who clones EchoMail just resolves the
  fork; no manual "edit a file in `~/Documents/`" required.
- **Reviewable history** — the trim and any future loosenings are commits,
  not in-place edits prone to vanishing on `git pull`.
- **CI-friendly** — same as above.
- **Optional upstreaming** — each constraint loosening can be PR'd to
  `soniqo/speech-swift` independently; if accepted, this branch shrinks
  toward upstream.

# AGENTS.md

`CLAUDE.md` is a symlink to this file: edit this one.

## This fork (Lacet)

This is `ybastide/lacet`, a personal fork of `ZigaoWang/zigzag`. Where this section and upstream's documents
disagree, this section is right.

[CONTRIBUTING.md](CONTRIBUTING.md) has the build, the tests, the code style and the commit format, and they apply here
too. Branches and pull requests go to `ybastide/lacet`, never upstream.

Worktrees go in `../zigzag-wt/<name>`, beside the main checkout, not in `.claude/worktrees/`, which isn't ignored here:
`git worktree add -b <branch> ../zigzag-wt/<name> origin/main`.

### Building and signing

- `project.yml` is the source of truth. Change settings there and run `scripts/generate.sh`, never in Xcode: Xcode writes
  its own edits to `Zigzag.xcodeproj`, which then block `git pull`. Discard those. Not plain `xcodegen generate`: it
  writes the app's two "Embed Dependencies" phases in either order, at random.
- The fork's team is `Q8YV24TK5X`, so a plain build signs. It's in `Config/Debug.xcconfig` for Debug and in `project.yml`
  for Release. Upstream's is `432GL3WKY2`: keep the fork's when a merge conflicts there. To sign some other way for one
  build, point `XCODE_XCCONFIG_FILE` at an xcconfig: it wins over every target's settings, and it's how CI signs ad hoc
  (`scripts/ci-prepare.sh`).
- Apple has not granted Lacet the passkey entitlement (`com.apple.developer.web-browser.public-key-credential`). The
  comments that say it has, in `project.yml` and `ZigzagRelease.entitlements`, are upstream's, about Zigzag.

### Installing a build

`scripts/lacet-release-build.sh` makes the Release app and prints the commands to notarize, staple and install it.
`scripts/release.sh` and `scripts/ExportOptions.plist` are upstream's: don't use them here.

An app that goes to `/Applications` must be notarized and stapled first, or 1Password stops working smoothly with it.
Two builds can have the same version and build number: compare `codesign -dvvv` CDHashes to tell them apart.

### Tests

- They expect US English. `scripts/test.sh` sets it; when you call `xcodebuild test` yourself, add `-testLanguage en
  -testRegion US`. With `-xctestrun` those two options are silently ignored.
- The displays must be awake, or popover and first-tab tests fail.
- Don't run `screencapture`: it brings up macOS's Screen Recording question.
- Timing tests can fail on a busy Mac. Run one alone before blaming a change.

### Merging from upstream

- After a merge, run `scripts/rebrand.py --sources`, then `scripts/generate.sh`. The top of [README.md](README.md) says
  how the name is applied.
- If upstream adds an `AGENTS.md`, the first merge conflicts. Keep this section first and put upstream's text below the
  marker; later merges then go through on their own unless both sides change the same lines.
- If upstream adds a `CLAUDE.md` that is a real file, git keeps our symlink and leaves theirs as `CLAUDE.md~<branch>`,
  again at each merge where they edited it. Keep the symlink, and bring their text or changes below the marker.

<!-- End of the fork's section. Upstream's own AGENTS.md, if it adds one, goes below. -->

# Swift formatting

Run `scripts/check-swift-format.sh` before pushing. Use `xcrun swift-format format --in-place <file>`
on files the check flags, then review the diff and run the check again. The rollout is per target.
Keep unrelated formatting out of changes to the browser and its tests. See
[Swift formatting in CONTRIBUTING.md](CONTRIBUTING.md#swift-formatting) for the current scope and Xcode version.

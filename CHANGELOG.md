# Changelog

## [3.1.1](https://github.com/tmux-revamped/tmux-logging-revamped/compare/v3.1.0...v3.1.1) (2026-12-29)

### Bug Fixes

* drop the fzf preview a person sets for files ([7971238](https://github.com/tmux-revamped/tmux-logging-revamped/commit/7971238537526ade76b45c9ec804fdb19db8051f))

## [3.1.0](https://github.com/tmux-revamped/tmux-logging-revamped/compare/v3.0.1...v3.1.0) (2026-12-29)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([fe57bf5](https://github.com/tmux-revamped/tmux-logging-revamped/commit/fe57bf5d0a2541f94019acadbfb9d9f514de2e66))
* offer no file after a fish option's value ([4220fc1](https://github.com/tmux-revamped/tmux-logging-revamped/commit/4220fc11f36ad5bd4018020241b28f676cd3e08c))

### Features

* draw a shorter log mark on narrow clients ([f67fa0d](https://github.com/tmux-revamped/tmux-logging-revamped/commit/f67fa0d443ab3a1f536cf20a81779b75c0dafaff))
* let narrow clients drop the logging status ([b531a4f](https://github.com/tmux-revamped/tmux-logging-revamped/commit/b531a4fe954ad241a7f21a847565e304ac1bf405))

## [3.0.1](https://github.com/tmux-revamped/tmux-logging-revamped/compare/v3.0.0...v3.0.1) (2026-12-03)

### Bug Fixes

* meet the family's lint and test rules ([9beb0d5](https://github.com/tmux-revamped/tmux-logging-revamped/commit/9beb0d5eb7ef9786db8c9f0fe4d6fe0f7b178892))

## [3.0.0](https://github.com/tmux-revamped/tmux-logging-revamped/compare/v2.0.2...v3.0.0) (2026-11-19)

* feat!: rewrite the plugin in POSIX sh ([fd48f30](https://github.com/tmux-revamped/tmux-logging-revamped/commit/fd48f30f41cb7dc84e1bd40efe306eb039fd0df7))

### BREAKING CHANGES

* the script moved from src/logging.sh to
bin/logging-revamped. A pane's log file is the pane option
@logging_revamped_file, where it was the global option
`@logging_revamped_file_<pane>`. @logging_status is no longer written. The
internal commands label_reply and search_reply are label-reply and
search-reply. bash is no longer required. A tmux option set to nothing
now means its default, where it used to stay empty.

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.2] - 2026-11-16

### Fixed

* The menu's Doctor popup ended with a bare `read -r`, which dash rejects
  with "read: arg count", so where tmux runs the popup through dash it
  closed before the report could be read. It now reads into a named
  variable, as POSIX requires.
* The tail, picker and menu commands, run from a checkout path holding a
  `#`, named the wrong path, because they doubled the `#` and tmux 3.6 and
  later expand no format in a popup's command. They now write each `#`
  through `printf '%b'`, so they read the same on every tmux version.

## [2.0.1] - 2026-10-27

### Fixed

* The key bindings and the control menu quote the plugin path, so the plugin
  works when installed under a directory whose name contains a space or a single
  quote.
* Live tail and log search quote the log file and plugin paths they open in a
  popup, so a path containing a space, a single quote or a `#` no longer breaks
  the command or gets expanded as a tmux format.

## [2.0.0] - 2026-10-17

### Changed

* **Breaking:** the control menu moves from `prefix + M-m` to `prefix + M-l`,
  the key the family allocates to this plugin, and `off` unbinds it. Every
  other action is unbound by default and stays in the menu: toggle `P`, save
  `M-p`, screenshot `M-P`, label `M-n`, window `M-w`, clear `M-c`, tail
  `M-t` and search `M-f`. Set `@logging_revamped_<action>_key` to bring a
  key back, for example `@logging_revamped_toggle_key 'P'`, and
  `@logging_revamped_menu_key 'M-m'` to keep the menu where it was.

### Fixed

* Prune, compress, and copy act only on the plugin's own `tmux-*` files, ordered
  by modification time, so prune deletes the oldest logs and copy takes the
  newest instead of following alphabetical order.
* Search runs the fzf picker and the pager inside a popup. The picker used to
  start from the `run-shell` job, which has no terminal to draw on.
* Logs are private to the owner. The log directory is created with mode 700 and
  every capture and live log file is created under umask 077, where they used
  to be world-readable.
* Compress leaves alone any file a pane is still logging to, instead of
  gzipping it out from under the running `pipe-pane`.
* The label and search prompts accept any text. A reply with a quote used to
  break the command, and one containing `#()` ran as a command; the reply is
  now handed over through a plugin option with `%%%` and never reaches a shell
  or a format.
* Logging a whole window records each pane's file, so live tail follows those
  panes instead of reporting them as not logged.
* `#{logging_status}` expands to a `#{?pane_pipe,...}` format instead of a
  `#()` job, so nothing runs in the background on each status redraw. Glyphs
  containing a comma or an ampersand render as written.
* The README states the real tmux floor, 3.2, and no longer claims the status
  glyph is exported as `@logging_status`.

## [1.2.0] - 2026-06-30

### Added

* Status indicator. `#{logging_status}` shows a glyph while the active pane is
  being logged, also exported as `@logging_status` for a theme to read.
* Live tail. Follow the file the current pane is logging to in a popup, without
  leaving the pane.
* Search saved logs. Grep across the log directory, pick a match in fzf, and
  open it at the matching line.
* Clear pane history, the one upstream action that was missing.
* Log the whole window. Start logging every pane in the current window at once.
* Labelled captures. Prompt for a note that is folded into the filename.
* Rolling session log. Append live logging to one growing file per session via
  `@logging_revamped_rolling`.
* Output-only capture. Drop prompt and command-echo lines for clean bug reports
  via `@logging_revamped_output_only`, with a configurable prompt pattern.
* Retention prune. Delete logs older than `@logging_revamped_retain_days` and
  trim the directory to `@logging_revamped_retain_max` newest files.
* Compress logs with gzip and copy the newest log to the terminal clipboard.
* A control menu for discoverability and a `doctor` capability report covering
  path writability and the optional tools each action needs.

## [1.1.0] - 2026-06-23

### Added

* Saved scrollback and screenshots now trim trailing whitespace from every
  line, so logs no longer carry a ragged right edge (upstream tmux-logging #43).

### Changed

* Reviewed the upstream `tmux-plugins/tmux-logging` issues. Session and window
  names with spaces are already sanitized into safe filenames (#65), the log
  path is configurable via `@logging_revamped_path` (#62), and ANSI escapes are
  filtered out by default with color as an opt-in (#67).

## [1.0.0] - 2026-06-22

### Added

* Toggle live logging of the active pane to a file via prefix + P.
* Save the full scrollback (prefix + M-p) or the visible screen (prefix + M-P).
* Safe filenames built from session, window, pane, and timestamp, every
  component sanitized so slashes and spaces never break the path.
* Configurable log directory, optional ANSI color retention, and configurable
  keys. No background process and no temp files.

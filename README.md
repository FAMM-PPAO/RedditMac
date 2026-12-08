<p align="center">
  <img src="docs/icon.png" width="128" height="128" alt="RedditMac icon">
</p>

<h1 align="center">RedditMac</h1>

<p align="center">
  A lightweight, native macOS app for Reddit, built with SwiftUI.<br>
  macOS 14 Sonoma or later · Apple silicon and Intel · about 1.4 MB
</p>

---

RedditMac puts Reddit in a real Mac app. You get a sidebar for your feeds
and favorite subreddits, a Safari-style toolbar, menu bar commands and
keyboard shortcuts, and links to other sites open in your default browser.

The content is Reddit's own website, so everything the site can do works:
voting, commenting, posting with images and video, chat, inbox, and
moderation. Nothing breaks when Reddit changes its API, because the app
doesn't use it.

> **Why not a fully native client?** Reddit stopped issuing new API access
> on October 31, 2026 and is closing its public Data API in March 2027,
> so a new third-party client can't get API keys. See [docs/PLAN.md](docs/PLAN.md).

## Download

1. Download **RedditMac-0.1.0.dmg** from the [Releases](../../releases/latest) page.
2. Open it and drag **RedditMac** onto **Applications**.
3. Open RedditMac from Applications. The first time, macOS blocks it,
   because the app isn't notarized by Apple. To allow it, either:
   - open **System Settings → Privacy & Security**, scroll down, click
     **Open Anyway** next to the RedditMac message, and confirm; or
   - run this once in Terminal:
     ```sh
     xattr -dr com.apple.quarantine /Applications/RedditMac.app
     ```
4. Sign in to Reddit inside the app. You stay signed in between launches.

To check the download, compare its SHA-256 with the one in the release notes:

```sh
shasum -a 256 ~/Downloads/RedditMac-0.1.0.dmg
```

## Features

- **Sidebar.** Home, Popular and All; your favorite subreddits, kept in
  alphabetical order; and Inbox, Chat, Profile and Saved.
- **Go to (⌘L).** Type `r/swift`, `u/someone`, a link, or search words.
- **Toolbar.** Back, forward, reload, a loading bar, a star to add the
  subreddit you're on to your favorites, and Share.
- **Mac behavior.** Swipe with two fingers to go back, pinch or ⌘+ / ⌘- to
  zoom, a file picker for uploads, and Google and Apple sign-in in a popup.
- **Your browser for the rest.** Links that leave Reddit open in your default browser.
- **Private.** No analytics and no servers of its own. The app talks only to Reddit.
- **Settings (⌘,).** Choose the start page, or sign out and clear all Reddit data.

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| ⌘L | Go to a subreddit, user, link, or search |
| ⌘1 to ⌘7 | Home, Popular, All, Inbox, Chat, Profile, Saved |
| ⌘[ / ⌘] | Back / Forward |
| ⌘R | Reload |
| ⌘+ / ⌘- / ⌘0 | Zoom in, zoom out, actual size |
| ⌘, | Settings |

## Build from source

You need macOS 14 or later and either Xcode 16+ or the Xcode Command Line
Tools (`xcode-select --install`).

```sh
git clone https://github.com/FAMM-PPAO/RedditMac.git
cd RedditMac

swift run                       # build and run for development
open Package.swift              # or open in Xcode and press ⌘R

scripts/bundle.sh               # build build/RedditMac.app (universal)
scripts/bundle.sh --install     # ...and copy it to ~/Applications
scripts/make_dmg.sh             # build build/RedditMac-<version>.dmg
swift scripts/make_icon.swift   # redraw the app icon into Resources/
```

If a script says "permission denied", run `chmod +x scripts/*.sh` once.

### Tests

```sh
swift test
```

With only the Command Line Tools installed (no Xcode), SwiftPM doesn't pass
the Swift Testing macro plugin to the compiler, so point it there:

```sh
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

## Project layout

```
Sources/RedditCore/      Pure logic: destinations, "Go to" parsing, link policy (unit tested)
Sources/RedditMac/       SwiftUI app, WebKit view, menus, settings
Tests/RedditCoreTests/   Swift Testing tests for RedditCore
Resources/               Generated app icon (not checked in)
scripts/bundle.sh        Builds the .app, optionally installs it
scripts/make_dmg.sh      Packages the .app into a .dmg
scripts/make_icon.swift  Draws the app icon
docs/PLAN.md             Architecture and roadmap
docs/releases/           Release notes
.github/workflows/        CI and release builds
```

## Making a release

1. Bump `VERSION` in `scripts/bundle.sh` and add `docs/releases/v<version>.md`.
2. Commit, then tag and push: `git tag v<version> && git push origin v<version>`.
3. GitHub Actions tests the code, builds the .dmg on macOS, and publishes a
   release with those notes, the .dmg, and its SHA-256.

To build a .dmg locally instead, run `scripts/make_dmg.sh`.

## Roadmap

Next up: keeping the sidebar in sync as you browse, tabs, j/k keyboard
navigation, and notifications for new messages. See [docs/PLAN.md](docs/PLAN.md).

## Disclaimer

RedditMac is an independent project. It isn't affiliated with, endorsed by,
or sponsored by Reddit, Inc. "Reddit" is a trademark of Reddit, Inc. Using
reddit.com inside the app is subject to Reddit's User Agreement.

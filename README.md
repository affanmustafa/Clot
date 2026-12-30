<p align="center"><img src="docs/icon.png" width="128" alt=""></p>

<h1 align="center">Clot</h1>

<p align="center">Press Play once and your project's apps, servers and terminals start in the right order.</p>

<p align="center">
<picture><source media="(prefers-color-scheme: light)" srcset="docs/projects-light.png"><img src="docs/projects.png" width="680" alt="Clot's window: three projects, each with a cover, app icons and a Play button"></picture>
</p>

Clot is a small, native project launcher for the Mac. Each project is a list of steps that open apps and run commands, and a step can wait for another one to be ready. Clot starts them, then gets out of your way.

It's written in [Blood](https://github.com/anomalyco/blood).

## Install

You need macOS 15 or later, on Apple silicon or Intel.

1. Download `Clot-VERSION.dmg` from the [latest release](../../releases/latest).
2. Open it and drag Clot to Applications.
3. Open Clot. macOS will say it can't verify the app, because this release isn't notarized by Apple. Click **Done**, go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway**. You only do this once.

If you'd rather not, [build it yourself](#build-it-yourself).

## Use it

1. Click **New Project**, name it and pick a cover.
2. Click **Add Apps** and tick the apps you need.
3. Click **Custom Command** for anything you'd type in a terminal. Pick its folder, where it runs, and which step it starts after.
4. Click **Done**, then **Play**.

<img src="docs/edit.png" width="680" alt="A project's steps, with what each runs and what it waits for">

A command can run in your default terminal, in a [Rex](https://www.superlogical.com/rex) tab, or in the background with no window.

### When a step is ready

| Step | Ready when |
| --- | --- |
| App | It has opened |
| Docker Desktop | Its engine answers |
| Terminal or Rex tab | The tab has opened |
| Background command | It finishes. If no step waits for it, it only has to run for 3 seconds |

If a step fails, Clot stays open and tells you why. **Try Again** runs only the steps that failed.

<img src="docs/failed.png" width="680" alt="A failed step with its reason, and buttons to show its log, close or try again">

### Keys

| Key | Does |
| --- | --- |
| ↑ ↓ | Choose a project |
| Return | Play |
| E | Edit |
| ⌘N | New project |
| Escape | Go back, or stop a launch |

## Good to know

- Clot runs the commands you give it, as you. Only add commands you trust.
- Clot doesn't stop servers for you. Playing a project again starts another copy of a background or terminal server that is still running. Rex tabs that are still running are reused.
- To make Rex switch to your project's session, turn on **Remote Control** in Rex's settings, under General.
- There's no account and no tracking. Clot itself never uses the network.

Your projects are in `~/Library/Application Support/Clot`, and the output of steps is in `~/Library/Logs/Clot`. To remove Clot, delete the app and those two folders.

## Build it yourself

Install [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28) and Xcode's command line tools (`xcode-select --install`), then:

```sh
blood run              # run it
blood test             # run the tests
scripts/package.sh     # build build/Clot.app and a DMG
```

To publish a version, raise `version` in `package.blood`, update `app/release-notes.md`, commit, push, and run `scripts/release.sh`. It uploads a draft release for you to check. To avoid the macOS warning, set the Apple Developer ID settings described in `scripts/package.sh`.

## License

[MIT](LICENSE). Clot includes parts of Blood, whose notices are in [app/licenses](app/licenses).

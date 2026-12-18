<p align="center"><img src="assets/nexus-logo.png" alt="Snake Nexus Security" width="660"></p>

# SNDE — Snake Nexus Desktop Environment

**Genesis v0.1.0 · Experimental Linux desktop shell**

A native C++17 and Qt Quick desktop session developed by Snake Nexus Security (Pty) Ltd. SNDE combines a custom QML interface with Openbox window management and Linux system information. It is part of the Snake Nexus Security OS research program, but can be developed as a separate project.

## Current capabilities in source

- Custom desktop background, top panel, launcher dock and application menu.
- Live CPU and memory utilisation, aggregate network throughput, clock and kernel version.
- System overview and system monitor windows.
- Four Openbox-managed workspaces with a workspace switching action.
- Launch installed applications through the desktop interface.
- Optional launcher for the separate Lucy AI application.
- X11 session startup with an XFCE recovery path on a nonzero shell exit.

## Architecture

| Layer | Implementation |
| --- | --- |
| Interface | Qt Quick / QML |
| Application backend | C++17, Qt 6 |
| Window manager | Openbox |
| Graphics/session | X11 |
| Build system | CMake and Qt resource compilation |
| System metrics | Linux procfs |
| Lucy integration | Optional external process launcher |

SNDE is **not** a standalone compositor or replacement for Openbox. It does not implement an independent package manager or bundle Lucy's AI models, private memory or runtime data.

## Design direction

![SNDE design concept, not a runtime screenshot](docs/design-reference.png)

*This supplied design reference illustrates the intended visual direction. Its panels, hardware values and features are illustrative and do not represent verified implemented capabilities.*

The supplied [historical preview](preview.png) is retained for provenance; its text rendered as missing-glyph boxes. Font rendering and current screen layouts still need validation.

## Development

Requirements declared by the project: Linux, C++17 compiler, CMake 3.20+, Qt 6.5+ (Quick and QuickControls2), and Ninja for the original build workflow. X11 and Openbox are required for the intended desktop session. See [build notes](docs/BUILD.md) for details.

From the repository root, verify the source snapshot:

```bash
python3 scripts/check_source.py
```

The check verifies preserved file hashes, Bash syntax, XML parsing, and the required desktop-entry fields. It does not run the session or compile the C++/QML implementation.

## Project status

This is an early development snapshot. The source has been reviewed statically; compilation, runtime behaviour, graphics compatibility and the XFCE recovery path were not verified in the review environment. See [source review](docs/SOURCE-REVIEW.md) and [development history](CHANGELOG.md).

## Developer

Snake Nexus Security (Pty) Ltd · South Africa

- Website: https://snakenexussecurity.netlify.app/
- Contact: snakenexusdev@gmail.com
- GitHub: https://github.com/Snake-Nexus-Security

No redistribution license is asserted yet. Confirm ownership and applicable third-party asset and dependency terms before public release.

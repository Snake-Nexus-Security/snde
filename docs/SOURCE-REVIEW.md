# Source review

Date: 18 December 2026
Input: SNDE-Source-Review-20261218-181901.tar.gz

## Verified

- 13 regular source/archive files; no absolute paths, traversal entries or links.
- CMake declares project version 0.1.0, C++17, Qt 6.5+ and the Quick/QuickControls2 modules.
- The supplied session script passed Bash syntax parsing.
- Openbox configuration parsed as XML; the two desktop entry files were checked for their expected basic fields.
- Four PNGs passed image validation.
- A focused scan found no matches for common access-token/private-key patterns or simple credential-variable assignments. This is not an exhaustive secret or security audit.
- All 13 supplied files are byte-identical in the package, with the original README and gitignore preserved under docs/original. The active README and gitignore have been expanded.
- No source modules or session scripts were executed. The review environment lacked a usable Qt 6 development toolchain and CMake; no C++ compilation or QML lint run could be verified.

## Known limitations and next validation targets

| Item | Observation |
| --- | --- |
| Font rendering | Supplied historical preview shows missing-glyph boxes instead of readable text. A fresh runtime test with appropriate installed fonts is required; the current source has not been visually tested here. |
| Panel layout | Several horizontal positions are fixed in QML, so overlap on smaller displays is possible. Test 1366×768 and other sizes. |
| Workspace indicator | Workspace 1 is emphasised by a constant comparison; verify and implement actual active workspace tracking in future development. |
| Status feedback | The QML notice and C++ notice property are separate; some application-launch feedback may not appear in the UI. |
| Lucy launcher | Availability is determined at startup; the check button is not a dynamic rescan. No Lucy code or data is included. |
| Session portability | Desktop entries and session configuration assume installation under /usr. Recovery is conditional on a nonzero shell exit and availability of XFCE. |
| Design reference | Concept artwork shows illustrative hardware values and features beyond this source. It is not runtime evidence. |
| Rights | Owner must confirm copyright and redistribution terms for artwork, third-party assets and dependencies before making the repository public. |

## Release checklist

- [ ] Compile the exact source with a supported Qt 6/CMake toolchain.
- [ ] Validate QML and collect a current, readable runtime screenshot.
- [ ] Test session launch and recovery in a controlled X11 test environment.
- [ ] Verify monitor data, application launch feedback and workspace state.
- [ ] Validate layout, fonts, resolution and multi-monitor behaviour.
- [ ] Review source, dependencies and redistribution rights.
- [ ] Document known limitations and tag tested source revisions.

The archive is a development source snapshot, not a certified desktop release.

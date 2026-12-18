# Build and test notes

The original project declares CMake 3.20+, a C++17 compiler, Qt 6.5 or newer, Qt Quick and Qt Quick Controls 2.

The intended session also uses X11, Openbox and wmctrl. Application launchers are optional and resolve installed executables at runtime: XFCE Terminal, xdg-open, Firefox, XFCE Settings, NetworkManager connection editor and an optional external Lucy launcher. XFCE is required for the intended recovery session.

## Build in a development environment

Use a Linux test VM or development account with the declared Qt SDK and Ninja already installed. From the source root:

```bash
python3 scripts/check_source.py
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel 1
```

The expected executable is build/nexus-shell. These commands are derived from the supplied project; no successful compilation is claimed in this source review.

## Test boundaries

Do not start a second window manager in a running desktop session. Test session startup in a disposable X11 VM with known-working Openbox and XFCE sessions. The original CMake installation targets and session launcher assume the /usr layout; verify the installation prefix before integrating a display-manager session. No host installation is needed to review this source.

Test the panel at different display sizes, font availability, application visibility and errors, four-workspace behaviour, closing/reopening windows, optional Lucy launching, clean session exit and the intended nonzero-exit recovery path.

The source does not include or install Lucy itself. Only configure its launcher to a trusted local executable you control. The shell starts applications with the current user's privileges.

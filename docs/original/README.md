# Snake Nexus Desktop Environment

SNDE is a native C++ and Qt Quick desktop session for Snake Nexus. It provides a wallpaper desktop, top panel, launcher dock, application menu, system overview, system monitor, application launcher, and a Lucy launcher. Openbox manages ordinary application windows, resizing, keyboard shortcuts, and four workspaces. XFCE remains available as the recovery session.

CPU, memory, network, clock, and kernel fields read from the running system. Applications launch only when installed. Lucy opens as a separate application when its launcher is available through `SNDE_LUCY_COMMAND`, `snde-lucy`, `lucy`, or `~/Snake-Nexus/Lucy/start-lucy.sh`. Lucy's own files and private memory databases are not bundled into the OS image.

## Build

On Arch Linux with Qt 6.5+, CMake, and Ninja:

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel 1
```

For an interactive session, start Openbox and then the shell:

```sh
openbox --sm-disable &
./build/nexus-shell
```

Install the session and shell with:

```sh
sudo cmake --install build --prefix /usr
```

Select **Snake Nexus Desktop Environment** in LightDM. The build also installs the session launcher and Openbox workspace configuration.

## Scope

SNDE is an X11 desktop session, not a Wayland compositor. It uses Openbox as its window manager. The Lucy panel launches Lucy as an independent app; Lucy's own UI, model service, and data are maintained in the Lucy project.

It is possible to run ORTS-MG on Linux. I have tested this on Arch Linux with Wine 5.11. 

It is required to download a build after https://github.com/perpetualKid/ORTS-MG/commit/53b832acd3744ddf6d6a9c3d793f4c975ff96e24

The updater is currently broken (https://github.com/perpetualKid/ORTS-MG/issues/50) so you will need to download builds from CI.

How To:
1. Create 64 bit prefix and install libraries: `$ WINEPREFIX="$HOME/ormg" winetricks corefonts dotnetcoredesktop3`
2. Install DXVK (https://github.com/doitsujin/dxvk) - refer to your distro's instructions on how to do this
3. Unpack the release into $HOME/ormg/drive_c

Run: `$ WINEPREFIX="$HOME/ormg" wine "C:\Program\netcoreapp3.1\Menu.exe"`

Before starting a session, make sure Logging is disabled. 

Notes:
* Performance is quite nice - I get 130FPS on a fairly crowded area with many objects on Intel integrated graphics. I get 160FPS with faster object loading with a budget dedicated graphics card (Nvidia 1650ti)
* It is easy to move the camera below the tracks which causes rendering issues.
* The "emulate a virtual desktop" feature in Wine does not work because of some DXVK issues.
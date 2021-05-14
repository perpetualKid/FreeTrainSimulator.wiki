# Running on Linux
It is possible to run ORTS-MG on Linux. This has been tested on Arch Linux with [Wine 5.11](https://www.winehq.org/announce/5.11) 

As the updater is currently having [some issue in Linux environments](https://github.com/perpetualKid/ORTS-MG/issues/50), you may need to download builds manually from CI channel. It is required to to download a build after after [1.3.7-ci.12*](https://ultimaterails.blob.core.windows.net/builds/1.3.7/ci/1.3.7-ci.7.zip) including [these changes](https://github.com/perpetualKid/ORTS-MG/commit/53b832acd3744ddf6d6a9c3d793f4c975ff96e24).

\* a more recent version 1.3.7-ci.34 can be downloaded here [1.3.7-ci.34.zip](https://ultimaterails.blob.core.windows.net/builds/1.3.7/ci/1.3.7-ci.34.zip)

## How To:
1. Create 64 bit prefix and install libraries: `$ WINEPREFIX="$HOME/ormg" winetricks corefonts dotnetcoredesktop3`
2. Install DXVK (https://github.com/doitsujin/dxvk) - refer to your distro's instructions on how to do this
3. Unpack the release into $HOME/ormg/drive_c
4. **REQUIRED FOR KEYBOARD INPUT** Open winecfg (`WINEPREFIX="$HOME/ormg" winecfg`) and under the Graphics tab, uncheck "Allow the window manager to control the windows"

Run: `$ WINEPREFIX="$HOME/ormg" wine "C:\Program\netcoreapp3.1\Menu.exe"`

### Notes:
* Performance is quite nice - I get 130FPS on a fairly crowded area with many objects on Intel integrated graphics. I get 160FPS with faster object loading with a budget dedicated graphics card (Nvidia 1650ti)
* It is easy to move the camera below the tracks which causes rendering issues.
* The "emulate a virtual desktop" feature in Wine does not work because of some DXVK issues.
* The amount of graphics card memory and other system parameters may not be obtained due to the lack of System.Management libraries.
* If there is the error of hostfxc.dll not found, please remove dotnet-host from the host (Linux) system.

![Linux Wine Screenshot](./media/LinuxWine.png)<br>

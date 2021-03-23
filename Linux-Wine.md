It is possible to get the menu (and not much else, as of 03/24/2021) to work with Wine.

How To:
1. Create 64 bit prefix and install libraries: `$ WINEPREFIX="$HOME/ormg" winetricks corefonts dotnetcoredesktop3`
2. Unpack the release into $HOME/ormg/drive_c

To run: `$ WINEPREFIX="$HOME/ormg" wine "C:\Program\netcoreapp3.1\Menu.exe"`

Tested on Arch Linux with Wine 5.11
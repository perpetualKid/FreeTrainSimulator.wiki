Welcome to the Open Rails Ultimate wiki!

## News

### [2021-02-15 Version 1.3.6-ci.9](https://ultimaterails.blob.core.windows.net/builds/1.3.6/ci/1.3.6-ci.9.zip)

To prepare full migration to .NET Core as underlying platform, the launcher (OpenRails.exe) will now show a "recommendation" message to install .NET Core 3.1 when not found. It's still possible to cancel and ignore that message and continue using .NET Framework 4.8 for now. This soft-upgrade should help to prepare for the final migration step, both as users can upgrade today already to use .NET Core, and also help to identify potential issues (if any).  

When .NET Core 3.1 is installed, the Launcher will automatically chose the OR binaries for .NET Core 3.1 (from the netcore31 folder), and the window title bar will change from the classic .NET Framework version

![.Net Framework Classic Header](./media/NetFxClassicHeader.jpg)<br>

to show that the .NET Core version is used

![.NET Core Header](./media/NetCoreHeader.jpg)<br>
Also in the log (if enabled), the Runtime will show appropriate version like <br>
`Runtime     = .NET Core 3.1.12 (64bit)`

The update to .NET Core version should not have negative impact on runtime performance or other. If the program behavior does change compared to the .NET Framework classic vereion,  please report issues or performance hits [here](https://github.com/perpetualKid/ORTS-MG/issues).

For further details on .NET framework versions for OR Ultimate, see [[.Net Framework]]
  
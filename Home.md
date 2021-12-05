# Welcome to the Open Rails Ultimate wiki!

## News

### [2021-12-05] Multiplayer Standalone Server
A long standing ask in the communities, ORTS-MG now includes a simple standalone server for multiplayer games. Available from version #1.4.4-dev.46, server can be started right out from Menu under Tools:

![Start Server](./media/Server_Menu.png)
 
Alternatively, one could simply use a commandline and start `.\multiplayerserver.exe` (Windows), or use `dotnet .\multiplayerserver.dll` (Linux, MacOS, Windows as well). A single parameter can be passed to configure a TCP Port, else the standard Port 30000 will be used. When started from the Menu, the configured port number will be used (50000 in the sample above).

Running under Window you may see a Firewall Warning at first start which you should carefully read before acknowledging.

Once started, the server window will print all communication to the output window: 
![Multiplayer Server Running](./media/Multiplayer_Window.png) 

All players will join the game as Multiplayer Client only, and the first client to connect will be appointed Dispatcher. If the current Dispatcher leaves the game, the server will appoint another player as new Dispatcher.

As always, if any issues, drop a note in the [Discussions board](https://github.com/perpetualKid/ORTS-MG/discussions) or the [Gitter channel](https://gitter.im/ORTS-MG/community).

### [2021-06-10] .NET Core (only) now!

Starting in version 1.4.1-dev.* which are currently been worked on, ORTS-MG is compiled for .NET Core only. While .NET Framework is now officially dropped and no further developed, for the moment it should still be possible for anyone interested to compile the code in .NET Framework 4.8. Upcoming code changes though will no longer be checked for backwards compatibility, and using newer C# 8 or C# 9 syntax may over time break compiler compatibility.

Providing only binaries for a single .NET platform also reduces the download package size by about half (going down from ~32MB to ~15MB). 
The OpenRails launcher code, which compiles as "OpenRails.exe" and was used to check prerequisites such as .NET Framework version and other dependencies, is no longer needed, and could be removed or ignored when directly using "Menu.exe" instead. To avoid confusion, we still kept the OpenRails.exe, however this is now really just a simple proxy to call the menu, with no other functionality in code.

If any issues around .NET Core in particular, or anything else, drop a note in the [Discussions board](https://github.com/perpetualKid/ORTS-MG/discussions) or the [Gitter channel](https://gitter.im/ORTS-MG/community).

### [2021-04-19 Updating the Updater](https://github.com/perpetualKid/ORTS-MG/releases/download/v1.3.21/v1.3.21.zip)

In version 1.3.21, the updater has gotten an update, and fewer options to chose from to reduce complexity. 
Users can chose to use stable public releases, this is the recommended option for general use.  
Optionally there are pre-release program versions. While these pre-release versions typically mark the finalization phase of a development cycle, i.e. for new features, there may still be some defects affecting the simulator. Using such version and provide feedback will help identifying bug or usability issues, we recommend these versions for experiencd users or advanced scenarios.   

Developer test releases are just that! They may include new feature in very early stages, to share some ideas and get early feedback, but may also contain serious defects still. It may also happen that features shows, may not further be developed or progress towards finalization. While we are interested (and in need) for any feedback, please keep the early state in mind.  

![Updater Options](./media/UpdaterOptions.png) 

As before, users can aslo chose how often the updater checks for new version. To opt-out of update recommendations or in cases where there is limited internet connectivity, move the slider to the left to disable the update check.

Updater does not send any data about current version or any else, all it does is fetching a list of available updates from an public feed, and locally compare with the current version.

### 2021-03-28 Works on Linux!

As reported from @HengYeDev, ORTS-MG is successfully tested to run on Linux! He has also posted a section in the [[Wiki|Linux-Wine]].

### [2021-03-15 Version 1.3.6-ci.16 New Track Viewer availble in CI Channel](https://ultimaterails.blob.core.windows.net/builds/1.3.6/ci/1.3.6-ci.16.zip)

New TrackViewer which was introduced previously, is now merged into regular code base and available in CI Updater Channel, and subsequently in other channels as they are released.

![TrackViewer Menu](./media/TrackViewerMenu.png)<br>

Give it try, and share feedback, and ideas for further development and improvement through the [Issue Tracker](https://github.com/perpetualKid/ORTS-MG/issues) and the [Discussions board](https://github.com/perpetualKid/ORTS-MG/discussions).

### 2021-03-09 New TrackViewer Preview

Still work in progress, sharing some details on a new version of [TrackViewer](TrackViewer.md):

Trackviewer is an open source program to view tracks and track items (signals, platforms etc) from a MSTS (Microsoft Trains Simulator) route. The viewing part of TrackViewer is very similar to the program MSTS TrackViewer, which is no longer developed.

With this new version, TrackViewer is becoming integral part of Open Rails Ultimate. While the current version of TrackViewer is still a suitable program, it had some legacy implementation details which made it difficult to maintain and update in the longer run. Therefore we've taken many of the great parts of the  existing, contributed TrackViewer, and compiled into a new application. 
Particular focus was set on performance, i.e. to use the program for very large routes (see below). Also there is a plan to use the TrackViewer implementation as base for Dispatcher View as well (which at that time is a wholly separate part in the software), which should clearly benefit both performance of Dispatcher Viewer, and general maintainability and extension options going forward.    

Below are some first screenshots.

In overview mode, the full route could be visualized. Beside of the rail track, also roads and corresponding details are displayed, such as car spawners and level crossings. A tile grid will show all tiles covered. 

![Route Overview](./media/TrackViewerPreview2.png)<br>


By zooming into the route, more details will be shown, such as track junction,  signals, platforms and sidings, or speed posts and mile posts.

![Route Details](./media/TrackViewerPreview1.png)<br>

To give a hint on the performance improvements made in this version, using the Norwegian [VBSR 8](https://trainsimulator.no/addoncatalogue/vbsr-8/) route, which stretches >500 km in each direction and covers >1850km of the railway network in Norway. See the CPU and Memory utilization highlighted for each version below.

### New TrackViewer
![Route Overview](./media/TrackViewerPreview_PerformanceNew.png)<br>

### Present TrackViewer (Contributed)
![Route Overview](./media/TrackViewerPreview_PerformanceLegacy.png)<br>

Stay tuned, TrackViewer will shortly become part of the update package.

![TrackViwer Menu](./media/TrackViewerMenu.png)<br>


### [2021-02-15 Version 1.3.6-ci.9 Preparing .NET Core Migration](https://ultimaterails.blob.core.windows.net/builds/1.3.6/ci/1.3.6-ci.9.zip)

To prepare full migration to .NET Core as underlying platform, the launcher (OpenRails.exe) will now show a "recommendation" message to install .NET Core 3.1 when not found. It's still possible to cancel and ignore that message and continue using .NET Framework 4.8 for now. This soft-upgrade should help to prepare for the final migration step, both as users can upgrade today already to use .NET Core, and also help to identify potential issues (if any).  

When .NET Core 3.1 is installed, the Launcher will automatically chose the OR binaries for .NET Core 3.1 (from the netcore31 folder), and the window title bar will change from the classic .NET Framework version

![.Net Framework Classic Header](./media/NetFxClassicHeader.jpg)<br>

to show that the .NET Core version is used

![.NET Core Header](./media/NetCoreHeader.jpg)<br>
Also in the log (if enabled), the Runtime will show appropriate version like <br>
`Runtime     = .NET Core 3.1.12 (64bit)`

The update to .NET Core version should not have negative impact on runtime performance or other. If the program behavior does change compared to the .NET Framework classic vereion,  please report issues or performance hits [here](https://github.com/perpetualKid/ORTS-MG/issues).

For further details on .NET framework versions for OR Ultimate, see [[.Net Framework]]
  
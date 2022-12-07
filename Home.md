# Welcome to the Open Rails Ultimate wiki!

## News

### [[2022-12-06]] .NET 6
Starting from versions 1.4.9 (including dev and rc builds), we have changed the codebase to run on the .NET 6 platform. This allowed also to update to the latest version of Monogame, and keep up with other changes and recent development from .NET.
When you download or updated to a new version, you will get a warning message when starting ORTS-MG but no corresponding .NET version is found. <br/>
Following the message you will be guided to download [.NET 6.0](https://dotnet.microsoft.com/en-us/download/dotnet/6.0). Please ensure to select the correct version ".NET Desktop Runtime", not ".Net Runtime" or "SDK" only. In most cases, you will need the x64 (64bit) version, unless your OS is limited to 32bit (x86) or you are running on ARM devices.<br/>

![](./media/Net6Download.png)


### [[2022-05-11] New Dispatcher View](https://github.com/perpetualKid/ORTS-MG/releases/tag/v1.4.8)
While work continues on new TrackViewer, release v1.4.8 now includes our entirely new Dispatcher View, which is sharing code base with TrackViewer and as such having the same, consistent "look and feel":

![Dispatcher View](./media/Dispatcher.png)

Providing an highly performant and intuitively simple to use interface, dispatcher also allow for detailed views of train, signal and switch information, and allows to set signals or switches.

In the meanwhile, TrackViewer had been renamed into "Toolbox" to show our ambitions to turn this into an full style editor, not only for tracks/paths, but potentially also allowing to create and edit activities.

### [2022-02-24] Updates on Trackviewer
Its been a while since we introduced a [new TrackViewer](https://github.com/perpetualKid/ORTS-MG/wiki/News-Archive#2021-03-09-new-trackviewer-preview) and a lot of progress has been made in the meanwhile.

![image](https://user-images.githubusercontent.com/7158903/155480639-37098557-1cf5-42e4-b56a-f9670395e86e.png)

Furthermore, the same code is now used for a new Dispatcher View while in-game as well. Still some work remaining (ie. to display active Train Paths), but we could slowly phase out the old code, focusing on the new, unified code base, making it far easier to bring changes, and have a familiar user interface across multiple views (Dispatcher, Track Viewer). Also, there is work ongoing to make the TrackViewer a multi-purpose editor and toolbox to create and update content. At the same point, relevant changes are readily available for Dispatcher as well (such as visual changes). A longer term idea also is to have Dispatcher as standalone tool running, some Proof of Concept is already showing promising results.

### [2021-12-05] Multiplayer Standalone Server
A long standing ask in the communities, ORTS-MG now includes a simple standalone server for multiplayer games. Available from version #1.4.4-dev.46, server can be started right out from Menu under Tools:

![Multiplayer Server Menu](./media/Server_Menu.png)
 
Alternatively, one could simply use a commandline and start `.\multiplayerserver.exe` (Windows), or use `dotnet .\multiplayerserver.dll` (Linux, MacOS, Windows as well). A single parameter can be passed to configure a TCP Port, else the standard Port 30000 will be used. When started from the Menu, the configured port number will be used (50000 in the sample above).

Running under Window you may see a Firewall Warning at first start which you should carefully read before acknowledging.

Once started, the server window will print all communication to the output window: 
![Multiplayer Window image](./media/Multiplayer_Window.png)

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

![Updater options](./media/UpdaterOptions.png) 

As before, users can aslo chose how often the updater checks for new version. To opt-out of update recommendations or in cases where there is limited internet connectivity, move the slider to the left to disable the update check.

Updater does not send any data about current version or any else, all it does is fetching a list of available updates from an public feed, and locally compare with the current version.

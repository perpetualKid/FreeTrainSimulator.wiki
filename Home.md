# Welcome to the Free Train Simulator wiki

## News

### [2025-01-08] Setting Profiles and new Content storage formats

What started as an effort to bring editing capabilities for Train-Paths to the toolbox, looks like ending up in a larger refactoring of some fundamentals of FreeTrainSimulator and underlying content file formats and internal storage options.  

[[Read more...|Content-Storage]]

### [2024-06-22] New GameSave Format

A new format is adapted internally both to store game state such as for Save States, but also used for online multiplayer games. This ensure better, type-safe handling in save and restore (or send and receive for multiplayer), and should allow for perpetually valid save states going forward.
Since implementation affected large areas of the source code, some minor inconsistencies may still occur which will need to be resolved over time.

The new state format should also pave the path to disect Dispatcher Viewer from the running Simulator (ActivityRunner), to have Dispatcher Viewer a standalone application which could connect to an online game, or the locally running simulator.

### [2023-12-06] .NET 8

The codebase is now updated to run on the .NET 8 platform, the current stable .NET version from Microsoft.
When you download or updated to a new version, you will get a warning message when starting Free Train Simulator and no corresponding .NET version is found.  

Following the message you will be guided to download [.NET 8.0](https://dotnet.microsoft.com/en-us/download/dotnet/8.0). Please ensure to select the correct version ".NET Desktop Runtime", not ".Net Runtime" or "SDK" only. In most cases, you will need the x64 (64bit) version, unless your OS is limited to 32bit (x86) or you are running on ARM devices. See also this section about [FreeTrainSimulator and .NET](.NET-Framework).

### [2023-01-12] Toolbox Path View, New Logo, New WindowManager

This new release has some changes and additions, many visible in the user interface.  

![Free Train Simulator Logo](https://user-images.githubusercontent.com/7158903/212161877-cb0a36a9-dcec-4705-865e-49c126c061ce.png)
Most visibly, a new logo has been chosen to make clear that parts of this software are an independent package.

The Toolbox application has been further developed. It not only shows routes, but also train paths can now be visualized and shown on the actual route!

![image](https://user-images.githubusercontent.com/7158903/212159053-d0915800-908a-4d26-92d3-05071f699fe1.png)

Using the "Train Path Details" view (F8), path nodes are listed and also marked if invalid (not on track). The actual marked path node is shown in map view, and will follow selection, so by scrolling through the list, the path can be easily followed.

![image](https://user-images.githubusercontent.com/7158903/212160403-52864434-ac16-4a55-b270-09636db72342.png)

Another detail are search/filter capabilities available in some windows, such as for Help (both in Toolbox and the actual Game Help), or Track Node Information.  

![image](https://user-images.githubusercontent.com/7158903/212160946-8acf7698-48b6-4283-9c10-3b4f9c7519b3.png)

By clicking on the header, a text input will appear, and the list of help commands is filtered to the search term.

![image](https://user-images.githubusercontent.com/7158903/212161077-54d2c67d-48cb-478b-8868-4585f0cb3d09.png)

Similarly, track nodes can be search by their index. If an appropriate track piece is found, the map view will be zoomed and focused on the actual track node.

![image](https://user-images.githubusercontent.com/7158903/212161532-fc5485c6-6ab4-4251-a323-6a74abf80811.png)

Also the in-game experience has gotten all the new window design, including updates to the HUD, with some updates to the layout and content. Also things like the integrated search/filter in the help window are available, making it more easy to find key commands.

![image](https://user-images.githubusercontent.com/7158903/212162969-78ecd3f5-08d6-4401-af6c-2bac60983dd7.png)

As always, if you're new or want to start fresh, download attached Program.zip, unzip, and run. Or if you already have a version, just use the integrated Updater. While this program package does share settings with other OR installations, Updater runs on a separate schema on it's own.

### [2022-12-06] .NET 6

Starting from versions 1.4.9 (including dev and rc builds), we have changed the codebase to run on the .NET 6 platform. This allowed also to update to the latest version of Monogame, and keep up with other changes and recent development from .NET.
When you download or updated to a new version, you will get a warning message when starting ORTS-MG but no corresponding .NET version is found.  

Following the message you will be guided to download [.NET 6.0](https://dotnet.microsoft.com/en-us/download/dotnet/6.0). Please ensure to select the correct version ".NET Desktop Runtime", not ".Net Runtime" or "SDK" only. In most cases, you will need the x64 (64bit) version, unless your OS is limited to 32bit (x86) or you are running on ARM devices.  

![DotNet6Download](./media/Net6Download.png)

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

As always, if any issues, drop a note in the [Discussions board](https://github.com/perpetualKid/FreeTrainSimulator/discussions) or the [Gitter channel](https://gitter.im/ORTS-MG/community).

### [2021-06-10] .NET Core (only) now

Starting in version 1.4.1-dev.* which are currently been worked on, ORTS-MG is compiled for .NET Core only. While .NET Framework is now officially dropped and no further developed, for the moment it should still be possible for anyone interested to compile the code in .NET Framework 4.8. Upcoming code changes though will no longer be checked for backwards compatibility, and using newer C# 8 or C# 9 syntax may over time break compiler compatibility.

Providing only binaries for a single .NET platform also reduces the download package size by about half (going down from ~32MB to ~15MB).  
The OpenRails launcher code, which compiles as "OpenRails.exe" and was used to check prerequisites such as .NET Framework version and other dependencies, is no longer needed, and could be removed or ignored when directly using "Menu.exe" instead. To avoid confusion, we still kept the OpenRails.exe, however this is now really just a simple proxy to call the menu, with no other functionality in code.

If any issues around .NET Core in particular, or anything else, drop a note in the [Discussions board](https://github.com/perpetualKid/ORTS-MG/discussions) or the [Gitter channel](https://gitter.im/ORTS-MG/community).

# News Archive 2022

Back to [[News]].

### [2022-12-06] .NET 6

Starting from versions 1.4.9 (including dev and rc builds), we have changed the codebase to run on the .NET 6 platform. This allowed also to update to the latest version of Monogame, and keep up with other changes and recent development from .NET.
When you download or updated to a new version, you will get a warning message when starting ORTS-MG but no corresponding .NET version is found.

Following the message you will be guided to download [.NET 6.0](https://dotnet.microsoft.com/en-us/download/dotnet/6.0). Please ensure to select the correct version ".NET Desktop Runtime", not ".Net Runtime" or "SDK" only. In most cases, you will need the x64 (64bit) version, unless your OS is limited to 32bit (x86) or you are running on ARM devices.

![DotNet6Download](./media/Net6Download.png)

### [2022-05-11] New Dispatcher View

While work continues on new TrackViewer, release v1.4.8 now includes our entirely new Dispatcher View, which is sharing code base with TrackViewer and as such having the same, consistent "look and feel":

![Dispatcher View](./media/Dispatcher.png)

Providing an highly performant and intuitively simple to use interface, dispatcher also allow for detailed views of train, signal and switch information, and allows to set signals or switches.

In the meanwhile, TrackViewer had been renamed into "Toolbox" to show our ambitions to turn this into an full style editor, not only for tracks/paths, but potentially also allowing to create and edit activities.

### [2022-02-24] Updates on Trackviewer

Its been a while since we introduced a [new TrackViewer](News-Archive_2021#2021-03-09-new-trackviewer-preview) and a lot of progress has been made in the meanwhile.

![image](https://user-images.githubusercontent.com/7158903/155480639-37098557-1cf5-42e4-b56a-f9670395e86e.png)

Furthermore, the same code is now used for a new Dispatcher View while in-game as well. Still some work remaining (ie. to display active Train Paths), but we could slowly phase out the old code, focusing on the new, unified code base, making it far easier to bring changes, and have a familiar user interface across multiple views (Dispatcher, Track Viewer). Also, there is work ongoing to make the TrackViewer a multi-purpose editor and toolbox to create and update content. At the same point, relevant changes are readily available for Dispatcher as well (such as visual changes). A longer term idea also is to have Dispatcher as standalone tool running, some Proof of Concept is already showing promising results.

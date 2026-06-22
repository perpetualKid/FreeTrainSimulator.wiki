# News Archive 2023

Back to [[News]].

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

![image](https://user-images.githubusercontent.com/7158903/212161532-fc5485c6-6ab4-4251-a323-6ab4-4251-a323-6a74abf80811.png)

Also the in-game experience has gotten all the new window design, including updates to the HUD, with some updates to the layout and content. Also things like the integrated search/filter in the help window are available, making it more easy to find key commands.

![image](https://user-images.githubusercontent.com/7158903/212162969-78ecd3f5-08d6-4401-af6c-2bac60983dd7.png)

As always, if you're new or want to start fresh, download attached Program.zip, unzip, and run. Or if you already have a version, just use the integrated Updater. While this program package does share settings with other OR installations, Updater runs on a separate schema on it's own.

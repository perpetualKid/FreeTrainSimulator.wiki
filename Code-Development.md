# Prerequisites

* [Visual Studio 2022 (any edition)](https://visualstudio.microsoft.com/vs/)
* [.NET SDK 6](https://dotnet.microsoft.com/en-us/download/dotnet/thank-you/sdk-6.0.404-windows-x64-installer)

Before building the source for first time (or after some major version upgrades when announced here), you will need to restore dotnet tools such as the Monogame effect code compiler [mgfxc](https://docs.monogame.net/articles/tools/mgfxc.html).
Unfortunately as of now, dotnet build does not restore tools itself ([dotnet bugtracker](https://github.com/dotnet/sdk/issues/4241)).

Use a Powershell or Developer Commandline, change to the "Source" folder, and run `dotnet tool restore`

```ps
cd .\Source
dotnet tool restore
```

The outcome should look similar to this:

![image](https://user-images.githubusercontent.com/7158903/207694962-1079c5a6-0609-4b0c-970d-8f358f22a0eb.png)

Once done, you can build the source from Visual Studio (Build --> Rebuild Solution) or run `dotnet build` from command line.

![image](https://user-images.githubusercontent.com/7158903/207696960-891aef84-83a3-487a-a69f-a4935e38c9c5.png)

## Wiki repository organization

Keep rendered wiki pages in the repository root for predictable GitHub Wiki page names, links, history, and web editing. Use the sidebar to express the reader-facing hierarchy rather than relying on page directories.

- Reserve unprefixed names for entry points and broad established pages such as `Home.md`, `News.md`, and `Profiles.md`.
- Give growing topic families a clear filename prefix, such as `MSTS-`, `News-`, or `Development-`.
- Keep every page basename unique across the repository so short internal page links remain unambiguous.
- Add each published page to `_Sidebar.md` under its reader-facing section.
- Write aliased GitHub Wiki links as `[[visible label|Page-Name]]`. The label comes first and the page target, with an optional `#section-anchor`, comes second.
- Give long technical pages a compact, curated **On this page** block near the introduction. Add only two to four durable category links beneath that page in `_Sidebar.md`; keep detailed subsection links on the page so global navigation does not become a second table of contents.
- Place images and other page assets under `media/<topic>/`; use stable relative paths and descriptive filenames.
- Place scripts, research workflow files, and agent support material under `.github/` rather than alongside published pages.
- Treat page renames or moves as migrations: update inbound links, sidebar entries, validators, and external references together.

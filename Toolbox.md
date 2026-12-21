# Toolbox

Toolbox is Free Train Simulator's companion application for exploring routes, inspecting railway infrastructure, and creating or repairing train paths. It is the replacement for the bundled legacy [[TrackViewer]], but uses a different editing workflow: place routing intent and let Toolbox resolve the track between those points.

This guide describes Toolbox in current development builds, which no longer bundle the legacy TrackViewer. Older packages may include both applications or have different Toolbox controls. The [[path-editing guide|Toolbox-Path-Editor]] covers authoring in detail.

**On this page**

- **Getting started:** [Typical uses](#typical-uses) · [Opening a route](#opening-a-route) · [Workspace](#workspace)
- **Exploring:** [Map navigation](#map-navigation) · [Infrastructure inspection](#infrastructure-inspection) · [Path inspection and chart](#path-inspection-and-chart)
- **Working with paths:** [Compare and combine](#compare-and-combine-saved-paths) · [Saving and session safety](#saving-and-session-safety)
- **Reference:** [Toolbox and Dispatcher](#toolbox-and-dispatcher) · [Current limits](#current-limits) · [Troubleshooting](#troubleshooting) · [Screenshots](#screenshots)

## Typical uses

| Task | Where to start |
| --- | --- |
| Learn an unfamiliar route or find a station, platform, or siding | Routes, Map View, and Route Navigation |
| Locate an infrastructure item mentioned in a diagnostic | Route Navigation's Track Item or Track Node search |
| Understand an existing train path and the stations it encounters | Path Editor's Paths and Editor tabs, then Path Chart |
| Compare alternative saved paths without editing them | Compare checkboxes in the Paths list |
| Create a path, extend it, or choose a different route through a junction | [Path-editing guide](Toolbox-Path-Editor) |
| Add waits, reversals, or a passing branch | [Path operations](Toolbox-Path-Editor#waits-and-operations) and [passing branches](Toolbox-Path-Editor#passing-branches) |
| Investigate a path that no longer resolves against the route | [Validation and repair](Toolbox-Path-Editor#validation-and-repair) |
| Join two saved main paths into a new path | [Combine saved paths](Toolbox-Path-Editor#combine-saved-paths) |

## Opening a route

1. Make sure your content folders are configured and imported through the Free Train Simulator Menu application. Toolbox reads the FTS content store; it is not a file browser for opening an arbitrary `.tdb` or `.pat` file.
2. Start `Toolbox.exe` from your Free Train Simulator installation. Toolbox uses the current [[configuration profile|Profiles]], including its content and Toolbox settings.
3. Choose **File > Open Route**, or show **View > Routes**.
4. In the Routes pane, select a **Content Folder**, then a **Route**. Selection starts route loading; watch the status and any error details before trying further actions.
5. Explore the map, or open **View > Path Editor** to select or create a path.

**File > Close Route** unloads the current route without exiting Toolbox. Closing or changing the route asks for confirmation if path changes would be discarded. Save wanted changes first; declining the confirmation keeps the current session.

With **Settings > General > Reopen last route on startup** enabled, Toolbox can restore the previous route, path, and map view at startup. Turn it off to start without a map while keeping your window layout and selected Settings tab. This does not restore unsaved edits and is separate from [[simulator session recovery|Content-Storage#choose-how-to-return-to-a-run]].

## Workspace

The central **Map View** is surrounded by tool panes. Use **View** to show or hide them. Panes can be docked, tabbed, floated, or auto-hidden, so their positions may differ from the examples.

| View menu entry | Purpose |
| --- | --- |
| Routes | Select a content folder and route; read its description and load status. |
| Route Navigation | Find stations, platforms, sidings, track items, and track nodes; inspect the selected result's details. |
| Map Inspector | Inspect live track, road, and nearby item details under the map pointer. |
| Path Editor | Select paths, inspect nodes and issues, edit metadata, and author paths. |
| Path Chart | Inspect the active path's main-route elevation, grade, curvature, and station encounters. |
| Help Window | Search the available commands and keyboard bindings. |
| Settings Window | Manage profiles and adjust appearance, colors, item visibility, logging, language, and view restoration. |
| Log Window | Read loading, editing, and persistence messages. |
| Debug Window | Inspect technical runtime and rendering information when troubleshooting. |

Window placement, docking layout, and the last Path Editor tab are persisted. **Settings > Reset to Defaults** resets the layout and appearance preferences after confirmation; it is not a path-repair command.

Toolbox lists use the standard row highlight for selection. In most lists, the selected row also has semibold primary text that stays emphasized when focus moves to another pane. In **Profiles**, semibold instead identifies the profile in use. A validation checkmark means a path or node is valid, and a checked **Compare** box enables an overlay; neither indicates row selection.

> **Screenshot placeholder TB-01 - Workspace.** Capture a loaded route with Routes, Map View, Path Editor, and the coordinate readout in the status bar visible. Include the View menu or label the panes. Planned asset: `media/toolbox/workspace.png`.

## Map navigation

- **Drag with the left mouse button** to pan.
- **Mouse wheel** zooms around the pointer.
- **Arrow keys** pan; **Page Up / Page Down** zoom in/out.
- **Shift** makes keyboard movement and zoom faster; **Ctrl** makes them slower.
- **R** resets the map zoom and location.
- **Right-click** the map, an active path span, or a path node for context-sensitive editing actions.

Map keyboard commands need map input. Click back into the map after typing in a tool pane; hovering it should not interrupt text entry. A pan drag does not place or move a path node.

Frequently used pane shortcuts are **F1** for Help, **F8** for Path Editor, **F10** for Settings, and **F11** for Logging. Use the Help pane for the complete command list. The chart has its own navigation keys, described below.

Open **Settings > Profiles** to see the active Toolbox profile and the profile list. The toolbar above the list groups **Create Profile** and **Duplicate Profile**, with **Delete Profile** separated from them; hover over an icon to see its action. **Create Profile** opens a temporary name editor in the list. Type the name and press **Enter** or select the **Save** checkmark beside the field. Press **Escape** or select **Cancel** (×) to close the editor without creating anything. You don't need to load a route, and creating a profile does not activate it or change the saved map view. The Settings pane remembers its selected tab per profile when Toolbox closes, independently of automatic route restoration.

To try a different map palette, select a profile and choose **Duplicate Profile**, then enter and save the copy's name in the list. This creates an independent profile in the shared Menu and Toolbox list, with the source's simulator settings, keyboard bindings, RailDriver settings, Dispatcher settings, and Toolbox preferences. It includes current Toolbox preference edits when the source is active. It does not copy Menu launch selections, the Toolbox workspace layout or last route, route files, saved games, or unsaved path edits.

Double-click a profile, or highlight it and press **Enter**, to switch. The profile Toolbox is using keeps its semibold name and **Active** label even when you highlight a different row for duplication or deletion. Switching reopens the Toolbox workspace and saves the selection for the next launch of Menu or Toolbox. It does not switch an already-open Menu window. If a route is loaded, you can reopen that same route or switch with the map closed.

Choose **Delete Profile** to permanently remove the highlighted profile and its stored settings after confirmation. Shared routes are not removed. If you delete the active profile, Toolbox closes the map and opens another profile, or uses fresh defaults if none remain. Close Menu before deleting a profile that it is using.

## Infrastructure inspection

Open **View > Route Navigation**:

1. Choose **Stations**, **Platforms**, or **Sidings** and filter by name. Selecting a result locates it on the map and publishes its details.
2. To investigate a numeric reference, choose **Track Item** or **Track Node**, select **Tracks** or **Roads**, enter the index, and choose **Find** or press Enter.
3. Use the bottom status bar to read the map pointer's tile indices and local offsets, each shown as a pair, followed by latitude and longitude where the map projection can resolve them.

Track-item indices and track-node indices are different reference types; rail and road databases also have separate indices. A number found in one search is not interchangeable with the same number in another. See [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]] for the technical background.

The result section (for example, **Selected Station** or **Selected Track Node**) shows the last successful selection or lookup for the active tab. It stays hidden until that tab has a result, and moving the pointer over the map does not replace it.

For live details, open **View > Map Inspector** in the lower-right pane beside Help and Debug Information. Move the pointer over the map to inspect the nearest track or road feature and any nearby item in separate collapsible groups. For a vector section, **Track / Road** can show the section index, length, direction, radius, and angle.

Map Inspector shows an **F6** hint while it follows the pointer. With the map focused, hover over a feature and press **F6** to hold both groups. The hint is replaced by a red **Frozen** label, but you can still pan, zoom, edit paths, and move between panes. Press **F6** again with the map focused or choose **View > Resume Live Inspection** to follow the pointer again. Changing routes clears the frozen details.

In **Settings > Item Visibility**, enable the required track, road, interactive, and other layers. Use a group’s header checkbox to show or hide all its layers at once, even when the group is collapsed. A mixed checkbox means some layers are visible; selecting it shows the whole group. The chevron only expands or collapses the list. **Colors**, **Use Font Outline**, and **Use Real Track Width** help adapt the schematic to the route and zoom level. Visibility changes affect presentation, not the underlying route.

> **Screenshot placeholder TB-02 - Route inspection.** Show a platform or siding in Route Navigation's result section and a vector section in Map Inspector. Planned asset: `media/toolbox/route-inspection.png`.

## Path inspection and chart

### Inspect a path

1. Open **View > Path Editor** and choose the **Paths** tab.
2. Select a path by name. The name header provides filtering for long lists.
3. Read **Path Details**, then switch to **Editor** to inspect its node list, selected-node Details, and Issues.

The selected path has a row highlight and a semibold name. A trailing **asterisk** identifies unsaved changes independently of selection. Validation indicators distinguish valid, invalid, and not-yet-validated paths; inspect the issue message rather than relying on the icon alone.

Selecting a path is not the same as checking its **Compare** box. Selection makes it the active path; comparison displays a separate saved baseline.

### Read the path chart

Choose **View > Path Chart**, or **Path actions > Show Path Chart** in the Path Editor.

The chart describes the **active path's main route**, not the terrain surface or every passing branch. It shows elevation, grade, and curvature against distance along the route, with station encounters and source annotations such as speedposts.

The chart has a minimum pane height so the plot, distance axis, and horizontal pan bar stay visible. Only the station list scrolls vertically. Speedpost and milepost rows appear only when their markers are in view, leaving more room for the plots otherwise. Point to or focus the compact cursor readout for the full values and any chart notes. If the chart is unavailable, the header shows the reason instead.

- Use the **mouse wheel** or **+ / -** to zoom.
- **Drag**, use **Page Up / Page Down**, or the horizontal scrollbar to pan the zoomed chart.
- **Arrow keys** select distance; **Home / End** select the route ends.
- Select a station encounter or chart position, then use **Show on Map** (pin icon) in the toolbar above the station list to center the route map there.
- Expand station groups to inspect their individual encounters. **Reset View** restores the full chart extent.

Distances and elevation follow the selected measurement units; curvature is explicitly labeled in `1/km`, with positive values to the right. Repeated station encounters are not necessarily duplicate data: a path can visit a station more than once.

**Station encounters are not scheduled stops. Speedpost annotations are not a calculated operating-speed profile.** The chart is an inspection tool, not a timetable, braking calculation, or guarantee that an activity will run correctly. If the path cannot supply a usable chart, read the displayed diagnostic and repair it rather than interpreting an incomplete profile as complete.

> **Screenshot placeholder TB-03 - Path chart.** Show the elevation/grade/curvature lanes, an expanded station group, selected values, and Show on Map. Planned asset: `media/toolbox/path-chart.png`.

## Compare and combine saved paths

### Compare without editing

In **Path Editor > Paths**, check **Compare** for up to **six saved paths**. Each overlay has a color swatch. Comparisons are independent of the active editor path and use saved data, not its unsaved changes.

This is useful for comparing platform approaches, alternative routings, or the saved baseline against an edited active path. Checking or unchecking an overlay does not modify the saved path. Comparison is read-only; it is not a way to edit several paths at once.

> **Screenshot placeholder TB-04 - Saved-path comparison.** Show two or more checked Compare boxes with their color swatches and matching map overlays. Include an active path with unsaved changes if this makes the saved-versus-edited distinction clearer. Planned asset: `media/toolbox/saved-path-comparison.png`.

### Combine two paths

Check **exactly two** saved paths, wait for them to load, and choose **Path actions > Combine Paths**. Toolbox searches supported connection orientations. One viable orientation combines immediately; if several remain, preview them in the Editor tab and explicitly choose **Accept orientation**. Equal-cost alternatives in the connecting route also require candidate acceptance.

Both inputs must belong to the current route and be complete main paths. Basic interior waits are supported; advanced operations and passing branches are not. An impossible or unsafe join is refused rather than guessed.

Success opens a **new unsaved path in view mode**, leaving both saved inputs and the checked overlays unchanged. Name and save the result, then unload/reopen it to inspect the persisted path. Choose **Continue path** explicitly to extend it. See the [[complete Combine workflow|Toolbox-Path-Editor#combine-saved-paths]] for cancellation and eligibility details.

## Author advanced path operations

Use the selected-node **Wait operation** inspector for wait-until, uncouple-and-wait, join/split, pass-red requests, and horn operations. Parameters are typed values, not numbers to enter into the basic-wait field. Imported unknown operation data remains preservable or explicitly clearable.

See the [[operation workflow and placement restrictions|Toolbox-Path-Editor#waits-and-operations]]. These are current FTS/Open Rails-derived operations, not universal original-MSTS semantics.

## Reverse a path with basic waits

**Path actions > Reverse Path** reverses a supported complete main path while preserving ordinary interior waits at their track locations and durations. It swaps endpoint labels, records one undo step, and does not save automatically.

See the [[reversal workflow and exclusions|Toolbox-Path-Editor#reverse-a-path]]. Whole-path Reverse and Combine both refuse advanced operations and passing branches.

## Saving and session safety

Toolbox writes **native FTS path models** to the separate [[FTS content store|Content-Storage]]. It does not write the imported MSTS/Open Rails `.pat` source files.

- Give a new path a meaningful **Name**, then choose **Save**. Its first native identity is derived from that name. Avoid filename-invalid characters.
- Saving an existing path updates its native identity. Changing its display Name alone is not a Save As operation.
- Saving a new path to an existing identity requires overwrite confirmation. Declining does not replace the target.
- **Save** reports the actual result. An access or write failure leaves edits available for retry; a blocked save provides validation guidance.
- Edits to saved paths can be retained in the Paths list while switching paths within the current route. Reselect the path to continue. This in-session retention is not disk persistence or autosave.
- **File > Exit** and the window's **X** save workspace settings and close without prompting when there are no unsaved path changes. If there are unsaved path changes, choose **Confirm Close** to lose those edits or **Cancel** to return and save them. Route changes also ask before discarding edits.

During placement, route-candidate selection, or a passing/combination decision, finish or cancel that interaction before saving or issuing conflicting edits. Previews are not saved edits.

## Toolbox and Dispatcher

Toolbox and the in-game Dispatcher share map technology and visual concepts, but serve different purposes:

- **Toolbox** works with route content and saved paths for inspection and authoring. No running train simulation is required.
- **Dispatcher** works with a running simulation and its operational state.

Inspecting a signal in Toolbox is not evidence of its live aspect in a running activity. Editing a path is not dispatching a train or changing a live train's route. Toolbox is not an activity or timetable editor.

## Current limits

Toolbox replaces TrackViewer's route-inspection and path-editing workflows, not every legacy utility. The limits below describe what Toolbox supports today, not a list of planned features.

- Routing is resolver-assisted, not manual node-by-node editing or **Take Other Exit**. Toolbox saves to the native FTS content store and does not write legacy `.pat` files.
- Passing authoring supports at most **two strictly separated branches**, each leaving and rejoining the main route. Nested, overlapping, touching, shared, and cross-route authoring is not provided.
- Combine handles **two saved main paths**, not three or more inputs, advanced operations, or passing branches.
- Whole-path reversal has a narrower event/topology scope than ordinary editing; see the [[path-editing guide|Toolbox-Path-Editor#reverse-a-path]].
- Route-wide validation reports problems; it does **not** automatically repair or save all paths.
- Saved paths cannot be deleted from Toolbox. **Continue** extends the end, not the start. **Move Node** uses preview and confirmation rather than continuous dragging.
- The map does not render terrain or distant mountains or support custom label authoring. The interactive Path Chart is available, but Toolbox does not export charts, station lists, or labels.

An imported path being readable does not imply that every topology or operation can be safely edited. Unsupported content is preserved for inspection or refused with diagnostics, not silently flattened.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| No expected content folder or route | Check the current profile and content configuration/import in the Menu application; reopen Toolbox after updating it. |
| Route loading fails | Read the Routes pane's status/error and Log Window. Check the installed content and referenced infrastructure before retrying. |
| Map keys do not respond after typing | Click into Map View; the text pane may still own keyboard input. |
| An expected platform, signal, or road is not visible | Check Item Visibility, zoom, and the correct rail/road search category. |
| Editing or Save is unavailable | Finish or cancel the pending interaction; check repair-mode and validation messages. |
| Combine Paths is disabled | Check exactly two saved inputs, wait for loading, and leave conflicting editor interactions. |
| Save fails or a path remains marked unsaved | Read command feedback and logging; correct the reported cause and retry. Do not exit expecting autosave. |
| A path is invalid or has no usable chart | Inspect Editor > Issues and use supported selected repair or re-resolution. |

For an ordinary session refresh, close/reopen the route or restart Toolbox. There is no external-file hot-reload workflow. See [[Logging]] for finding persistent logs when reporting a problem.

## Screenshots

The labeled placeholders on this page and in the [[path-editing guide|Toolbox-Path-Editor]] describe screenshots to capture manually later. They are not missing-image links.

Capture the current desktop UI, include the relevant tool panes and command feedback, and use redistributable content without private paths or user information. Store the images under `media/toolbox/` using the suggested descriptive filenames, then replace each placeholder with a relative image link and caption. Historical TrackViewer screenshots remain in the news archives; they should not illustrate current Toolbox controls.

## Maintenance references

The [release notes](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/WHATSNEW.md) record the replacement of TrackViewer by Toolbox. For the current implementation, see the [Toolbox source](https://github.com/perpetualKid/FreeTrainSimulator/tree/development/Source/Toolbox). These references describe FTS behavior, not a universal MSTS editor or runtime contract.

# Toolbox path editing

Use [[Toolbox]] to create, inspect, extend, and repair **native FTS train paths**. This guide describes the current assisted editor, not legacy TrackViewer's manual-node workflow.

Start with the [[Toolbox overview|Toolbox#opening-a-route]] to load a route, arrange the workspace, and learn map navigation. Imported `.pat` files remain unchanged: edits are saved to the separate [[FTS content store|Content-Storage]], not exported back to MSTS/Open Rails.

**On this page**

- **Authoring:** [Editing model](#editing-model) · [Create a path](#create-a-path) · [Route candidates](#route-candidates) · [Change or extend a path](#change-or-extend-a-path)
- **Operations:** [Waits and operations](#waits-and-operations) · [Reversal](#reverse-a-path) · [Passing branches](#passing-branches)
- **Saved paths:** [Combine](#combine-saved-paths) · [Save and reopen](#save-and-reopen)
- **Recovery:** [Validation and repair](#validation-and-repair) · [Undo and cancellation](#undo-and-cancellation)

## Editing model

You place **start**, **end**, and **via** points to express where a path should go. Toolbox resolves the connecting track and materializes the intermediate nodes. Waits, reversal points, and passing branches add further intent.

The Editor node list therefore contains both your routing choices and resolved intermediate points. An interior point labeled **Via** is not necessarily a point you explicitly placed. Do not try to reproduce every track node manually.

Each stored point retains its track reference and location. If the track reference no longer agrees with the location, Toolbox can resolve from the location and report the mismatch. Re-resolution is not permission to relocate an invalid path silently.

### Workflow states

| State | What to do |
| --- | --- |
| Viewing / idle | Inspect nodes, edit permitted metadata, or begin a supported command. |
| Placement | Choose a valid track position, inspect the preview, then confirm or cancel. |
| Building a route | Add route points progressively, then finish at the last committed point. |
| Choosing a route | Preview the alternatives for each affected span and explicitly accept. |
| Passing rejoin / guided via | Select a later main-route node, then resolve the branch directly or through one chosen via. |
| Choosing a combination orientation | Preview a supported order/direction for two saved inputs, then accept or cancel. |
| Repair mode | Inspect fatal issues and use permitted repair/clearing operations; normal runtime route rendering is disabled. |
| Saving | Wait for the actual save result before switching context or retrying. |

Only one transient interaction owns the editor at a time. Saving, undo/redo, and conflicting mutations may be unavailable until that interaction is accepted or canceled. Command feedback appears below the tabs when there is a message to show.

The main toolbar holds New, Save, Undo, Redo, and the **Path actions** menu. The **Editor** tab has its own toolbar above the node list. **Set start**, **Set end**, and **Continue path** are available when no interaction is in progress; in narrow panes, look for them in the toolbar overflow menu. A divider separates those commands from **Node actions**, which stays on the toolbar and applies to the selected node. During an interaction, follow the instructions above the labeled workflow buttons, which wrap in narrow panes.

**Node details** opens below the list when you select a node. The list starts at about three single-line rows so there is more room for details. Drag the divider, or focus it with **Tab** and press **Up** or **Down**, to adjust the split. Collapsing details gives the space back to the list and stays in effect as you move between nodes. Reopening restores your split in the current Path Editor window.

## Create a path

1. Load the route and open **View > Path Editor**.
2. Choose **New path** (+) in the toolbar. Toolbox opens the **Editor** tab and begins start placement.
3. Choose a track location on the map. Inspect the preview, then click without dragging, press **Enter** with map input active, or choose **Confirm placement**.
4. After placing the first start, progressively choose further track locations and commit them with **Add route point** or a map click. Toolbox resolves each new span rather than requiring every intermediate track node.
5. If a span has alternative routes, [preview and accept its candidates](#route-candidates) before continuing.
6. Add at least one route point, then choose **Finish path**. This finishes at the **last committed route point**, not an unconfirmed hover position. The map context menu also offers **Finish Path Here** to resolve and finish at a chosen location.
7. In **Paths > Path Details**, enter a meaningful **Name**, **Start**, and **End**, and set **Player Path** as appropriate.
8. Choose **Save path** (disk icon), wait for success, then unload/reselect the saved path to check the persisted result.

**Start** and **End** in Path Details are descriptive metadata, not geometric placement controls. Changing those texts does not move the path endpoints. **Player Path** is path metadata; it does not create an activity or prove that a service is configured to use the path.

**Path Details** and **Node details** use a two-column **Property / Value** inspector. When no path is open, **Path Details** is hidden so the path list can use the full tab height. Edit path fields in **Metadata**; **Summary** shows read-only values such as path length, node count, and validation flags. Use the shaded section headers to collapse or expand the groups independently; both start expanded. A small chevron points right when collapsed and down when expanded. Each inspector scrolls as a unit.

> **Screenshot placeholder TB-05 - Creating a path.** Show the Editor during progressive building, with the committed start, the route-point preview, and Add route point / Finish path controls. Planned asset: `media/toolbox/path-building.png`.

## Route candidates

When routing intent admits equal-cost alternatives, Toolbox asks you to choose rather than silently deciding.

1. In the Editor's **Choose route** panel, select the affected **Route span**.
2. Select an alternative to preview it on the map. **Tab / Shift+Tab** cycle candidates when map input is active.
3. Check the actual track traversal, especially in junctions, yards, and parallel tracks.
4. Choose **Accept candidate**, or press **Space** with map input active.
5. Repeat for remaining ambiguous spans. Use the panel's **Cancel** button or **Esc** to abandon the pending decision.

Previewing or cycling does not accept a route. Guided passing creation can require a separate acceptance for each leg. A refused or canceled resolution leaves the previously committed path unchanged.

If the desired route is not among the offered alternatives, add or move a via to constrain it. The resolver uses bounded span searches; it does not promise to enumerate every possible longer detour or automatically choose a longer upstream approach to rescue a later dead end.

> **Screenshot placeholder TB-06 - Route choice.** Show two alternative map traversals, the Route span/candidate list, and Accept candidate. Planned asset: `media/toolbox/route-candidates.png`.

## Change or extend a path

Select a saved path in **Paths**, then select a node in **Editor** to use **Node actions**, or use the map's right-click menu. If no node is selected, the **Node actions** dropdown prompts you to select one. Available actions depend on the selected node, topology, and current interaction.

A row highlight and semibold primary text identify the selected path, node, or issue. Validation icons, unsaved-change asterisks, and the **Compare** checkboxes indicate separate states. On the **Paths** tab, validation icons are centered, and the **Compare** checkbox and swatch are centered together in the available column space. The swatch beside a checked box matches the saved path's overlay on the map.

When the path list in **Paths** or the node list in **Editor** gets shorter, it scrolls if needed to keep the selected row in view.

### Endpoints and vias

- **Set start / Set end** begin endpoint placement. Choose and confirm the new track position; inspect the re-resolved route and accept any candidates.
- **Insert Via Point Here** on a path span constrains its routing through that track location.
- **Move Node** begins an explicit move preview. Choose a valid track location and confirm it; dragging remains map panning, not continuous node dragging.
- **Remove Via Point** removes a supported interior routing point and re-resolves the affected route. With map input active, **Delete** invokes supported selected-via removal, not saved-path deletion.
- **Remove Rest of Path** truncates after the selected location when topology permits. It is not a way to discard unsupported branch ownership.

Passing starts/rejoins and other structurally significant nodes do not support every generic move/removal command. A command's absence or refusal can protect the graph; inspect its diagnostic rather than forcing a manual file change.

### Continue from the end

Choose **Continue path** on a complete idle path, including a clean reopened path. Add further route points and finish again. You do not need to make an unrelated edit first.

Continue extends the current endpoint; it does not prepend before the start. Combined results open in view mode, so Continue must also be requested explicitly for them.

## Waits and operations

In **Editor**, select a node and use the **Wait operation** section of **Node details**. The wait section shows only the fields for the chosen operation. **No wait point** is the default for an editable node without a wait and the choice for removing an existing wait. If editing is unavailable, the inspector shows the stored operation read-only and only offers **No wait point** when removal is permitted. **Technical details** starts expanded to show track references and next-node links; collapse it if you don’t need those rows.

| Choice | Input / intent |
| --- | --- |
| Basic wait | A duration of **1 to 29,999 seconds**. |
| Wait until time | A time of day entered as **HH:MM**. |
| Uncouple and wait | Cars to keep, a wait duration, and whether to **Keep rear**. |
| Join or split | A parameterless current-FTS operation. |
| Request to pass red signal | A parameterless request; not an unconditional permission to pass any red signal. |
| Blow horn | **Single blast** (1 to 10 seconds) or **American sequence** (no duration setting). |
| Imported operation | Inspect and preserve an unknown imported code, or explicitly clear it; do not reinterpret it as a duration. |

Choosing an operation with parameters only previews its fields. Press **Enter** to accept the displayed values, or change a parameter and then leave the wait section. You can **Tab** between fields without submitting a partial operation. Operations without parameters are accepted on **Enter** or when you leave the section. Choosing **No wait point** follows the same rule: it removes existing wait data, or leaves the node unchanged if it has no wait. **Esc** restores the last accepted operation. A valid change is one undoable edit; invalid values leave the stored operation unchanged and show feedback. **Wait until** uses a 24-hour clock with two digits per field, such as **07:00**.

Values of **30,000 or more are not ordinary wait durations**; legacy compatibility codes may encode operations instead. Use the typed inspector rather than typing an encoded number into the basic-wait field.

These operations describe the **current FTS/Open Rails-derived compatibility workflow**, not universal original-MSTS semantics. Saving the operation, displaying it, or starting a simulation does not establish its actual execution in every activity mode. Test the relevant service/activity behavior when relying on advanced operations.

### Event placement restrictions

Normal Save refuses known cases where the Simulator cannot preserve the intended meaning, including:

- an event on the first main node;
- a wait or reversal at a junction;
- combined wait/reversal data on one node;
- events inside passing-branch interiors;
- multiple reversals within one continuous vector occurrence;
- a passing projection that changes main-event participation.

Place events on eligible ordinary main-path nodes, follow the issue's suggested action, and recheck before saving. Imported unknown operations can remain preserved; adding new supported operation data is not a reason to rewrite them silently.

### Compatibility representation

Native storage records the operation type and typed duration, time-of-day, car-count, and keep-rear fields. The Runtime compatibility codec projects these to legacy/current consumer integers: wait-until `3HHMM`, uncouple `4NNSS` / `5NNSS`, join/split `60001`, pass-red request `60002`, and horn `60011`-`60021`. Unknown imported codes retain opaque data rather than being silently converted to basic waits.

These codes explain imported values; they are not the recommended authoring input. Whole-path Reverse and saved-path Combine refuse advanced operations.

> **Screenshot placeholder TB-07 - Operation inspector.** Show an eligible selected node and the inline parameter fields for a wait operation. Planned asset: `media/toolbox/path-operation.png`.

## Reverse a path

Distinguish **Set Reversal Point** from **Reverse Path**:

- A **reversal point** marks a change of direction within a path. Use Node actions or the node context menu to set/clear it where supported.
- **Path actions > Reverse Path** creates the opposite traversal of the whole active main path.

Whole-path Reverse supports a complete, unambiguous main path and ordinary interior basic waits. Their locations and durations stay unchanged while traversal order reverses. Endpoint labels swap; identity and other metadata remain unchanged. The command preserves view/edit mode, records one undo step, and does not save automatically.

It refuses passing branches, advanced operations, existing reversal markers, endpoint/junction waits, repeated or ambiguous routes, and malformed data. Both directions must pass normal save validation.

Review the result and its metadata before saving. A refused reversal leaves the committed path unchanged; it is not permission to drop its events to make reversal succeed.

## Passing branches

A passing branch leaves the main route at one node, follows a **physically distinct** track traversal, and rejoins a **later main-route node**.

### Direct rejoin

1. Select an eligible main-route node and choose **Start Passing Branch**.
2. Select a later main-route node as the rejoin.
3. Choose **Rejoin at selected node**, or **Rejoin Passing Branch** from its context menu.
4. Preview and explicitly accept any candidate choices. The complete branch is committed only after its route is valid.

### Rejoin through one chosen via

If direct routing does not express the intended passing track:

1. Start the branch and select its later main-route rejoin.
2. Choose **Rejoin with one passing via**.
3. Pick a track position for the passing via and inspect its preview.
4. Choose **Confirm passing via**.
5. Explicitly preview and accept any ambiguous route legs. Confirming the via alone does not accept those legs.

Use the panel's **Cancel** button, **Esc**, or **Cancel Passing Branch** where shown to abandon the draft without publishing a partial branch.

### Supported topology and maintenance

- Author at most **two strictly separated branches**, both attached to the main route.
- Touching, nested, overlapping, shared, and cross-route branch authoring is not supported.
- Supported branch interiors can be moved or removed when ownership is unambiguous. Use **Remove Passing Branch** to remove the branch as a whole.
- Start/rejoin nodes are not generic movable/removable vias. Truncation must preserve unrelated complete branches.
- Arbitrary additional-via insertion into an existing passing branch is not provided.

The two-branch ceiling is an **authoring limit**, not a rule that imported paths with more branches must be discarded. Some imported topology remains inspectable or locally repairable without becoming supported new authoring.

> **Screenshot placeholder TB-08 - Guided passing branch.** Show the main-route start/rejoin, the distinct passing-track via preview, and Confirm passing via. Planned asset: `media/toolbox/passing-branch.png`.

## Combine saved paths

Combine creates a new path from two **saved baselines**, not from unsaved active-editor changes.

1. In **Paths**, check **Compare** for exactly two different saved paths in the current route. No active editor path is required.
2. Wait for both baselines to load. Choose **Path actions > Combine Paths**; it is disabled with zero, one, or three or more checked inputs, or during conflicting editor work.
3. Toolbox tries supported input orders/directions and connecting routes. One viable orientation combines immediately; with several, select one in the **Editor** tab to preview it and choose **Accept orientation**.
4. Explicitly accept any equal-cost connecting-route candidates. Connections must not introduce overlap with the retained route.
5. During preparation, **Path actions > Cancel combining paths** cancels the work; pending orientation/candidate panels also provide cancellation.
6. On success, the result opens as a **new unsaved path in view mode**, with fresh undo history. Both saved sources and their comparison overlays remain unchanged.
7. Give the result a new Name, save, then unload/reopen it. Choose **Continue path** separately if further extension is wanted.

Inputs must be complete reachable main paths with one Start and End. Only bounded **basic interior waits of 1 to 29,999 seconds** are supported; their track locations and durations survive reversed input orientations. Endpoint/junction waits, reversal markers, passing branches, and advanced operations are refused. Unsafe, unconnectable, malformed, or unreadable inputs produce guidance rather than a guessed result.

Changing checked inputs or switching/editing the active path cannot commit stale preparation. Failure/cancellation leaves the committed editor model/history unchanged. Edits to an outgoing saved path retain the usual in-session reselection behavior.

Combine uses the existing Compare checkboxes. There is no separate source picker or legacy Append workflow.

## Save and reopen

1. Finish or cancel pending placements and route decisions.
2. Check the main route, branches, metadata, and **Issues**.
3. Give a new path a valid **Name** in **Paths > Path Details**. On its first save, the trimmed name supplies the native path identity.
4. Choose **Save**. If that new identity already exists, confirm replacement only if intended.
5. Wait for **Path saved.** and the updated dirty indicator.
6. Unload/reselect the path, or close/reopen the route, to check its saved route, events, and branches.

For an existing saved path, Save updates its native model under the existing identity. Renaming its display Name does not produce a separate Save As copy. A new or combined path is independent only when saved to a different identity.

Blocked saves surface validation and suggested repair; write/access failures leave edits available for retry. No successful-looking preview or in-session path switch substitutes for a successful save.

The legacy `.pat` remains read-only. A native saved path is for FTS consumption, not a new `.pat` file that can be handed to a legacy editor.

## Validation and repair

### Investigate a selected path

Open the **Issues** tab beside **Editor**. Its count covers the current path, regardless of which node is selected. Select an issue to highlight its target on the map and read its **Message** and **Suggested Action**. For an ambiguous route, **Show route candidates** opens the matching span in **Editor**. When Save is blocked, Toolbox opens **Issues** and selects the blocking diagnostic if one is available.

Fatally invalid paths open in **repair mode**. Their stored content and diagnostics remain available even though normal runtime route rendering is disabled.

Use the permitted repair for the reported problem:

- **Repair node** in a repairable issue, or **Repair Node** in Node actions.
- **Path actions > Re-resolve path** to resolve the whole path against the current track.
- A supported local move/reposition when node ownership is provable.
- **Clear Wait Point** or **Clear Reversal Point** to remove unsupported event data explicitly.

Repair/re-resolution can require candidate selection and remains subject to topology and event safeguards. Review the result, then **Save** explicitly. A readable imported graph is not automatically a safely editable or saveable graph.

> **Screenshot placeholder TB-09 - Repair diagnostics.** Show the repair-mode banner, a selected issue's Message and Suggested Action, and Repair node when available. Planned asset: `media/toolbox/path-repair.png`.

### Validate the route's paths

Choose **Path actions > Validate all paths** to refresh route-wide validity results. This is a **reporting workflow**, not batch automatic repair or batch saving.

Select an affected path, inspect its issues, apply supported repairs, and save it individually. Disconnected or unsupported topology must not be silently flattened or stripped to obtain a valid indicator.

## Undo and cancellation

- Use the toolbar **Undo / Redo**, or **Ctrl+Z / Ctrl+Y / Ctrl+Shift+Z** with map input active, for accepted editor mutations.
- A successful accepted mutation creates an undo step. Previewing, failure, and cancellation do not.
- **Esc** or the workflow panel's **Cancel** button abandons the current placement or decision, restoring its committed baseline. It does not erase unrelated previously accepted edits.
- **Path actions > Cancel new path** abandons the active unsaved new path. This is distinct from canceling only a placement.
- Unsaved edits to saved paths may survive switching within the same route, but not discarding the route or exiting. Save wanted changes before either.

See the [[Toolbox safety and troubleshooting guidance|Toolbox#saving-and-session-safety]] for close/exit confirmation, persistent logging, and retry behavior.

## Maintenance references

Current behavior and boundaries are grounded in the [Toolbox path-editor architecture](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Docs/ToolboxPathEditorRoadmap.md), [editor UI](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Toolbox/Views/TrainPathToolView.xaml), and [native save identity handling](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Toolbox/PathEditing/TrainPathSaveRequest.cs). For the legacy serialized format rather than Toolbox usage, see [[MSTS path files|MSTS-Path-Files]].

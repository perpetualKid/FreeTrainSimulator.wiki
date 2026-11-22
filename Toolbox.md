# Toolbox

Toolbox is the editor- and inspection-oriented companion application for FreeTrainSimulator. Historical news posts may still refer to earlier TrackViewer work; that effort evolved into the current Toolbox direction.

## Current coverage

Toolbox uses resolver-backed anchors rather than legacy manual node-by-node path editing. Paths are stored as native FTS models; direct legacy `.pat` authoring is outside this workflow. Historical context and screenshots remain in [[News Archive 2023|News-Archive_2023]] and [[News Archive 2022|News-Archive_2022]].

## Compare and combine saved paths

1. Load a route and open the **Paths** tab. Use the existing **Compare** checkboxes to display saved paths independently of the active editor path. Up to six saved overlays are supported.
2. Check exactly two saved paths and wait for their saved baselines to finish loading. No active path is required; unsaved editor changes are not used as Combine inputs.
3. Choose **Path actions > Combine Paths**. The menu remains visible but is disabled for zero, one, or three or more checked paths, or while the editor is busy.
4. Toolbox resolves a connecting span, trying reversal of either input. One viable, non-overlapping orientation combines immediately. If several remain, the Editor tab offers their input directions and endpoints: select an orientation to preview it, then choose **Accept** or **Cancel**. Preview leaves the active path and its undo history unchanged. Unconnectable inputs are refused rather than guessed. Equal-cost alternatives within a connecting span remain a separate route-candidate workflow; every alternative must avoid overlap with the rest of the path.
5. While preparation runs, **Path actions > Cancel combining paths** cancels it. Changing the checked inputs or editing/switching the active path cannot commit stale work.
6. Success opens a new unsaved path in view mode with fresh history; it does not start interactive editing automatically. Unsaved edits to an outgoing saved path are retained in the Paths list for reselection, just as with ordinary New/path switching. Both saved inputs and the checked comparison overlays remain unchanged. Save the result under a new identity, then unload/reopen it to use the persisted combined route. Use **Continue Path** explicitly if you want to extend it further.

Both inputs must be complete main paths in the current route. Ordinary interior waits of 1 to 29,999 seconds are supported and retain their locations and durations, including when one or both inputs is reversed. Waits at endpoints or junctions, reversal markers, encoded operations and passing branches remain unsupported. Refused or unreadable inputs leave the active model/history unchanged and provide retry guidance. Automated WPF menu/checkbox, session and native save/reopen checks cover this workflow; the user approved the original desktop workflow on 17 November 2026 and interactive validation of the basic-wait extension on 21 November 2026. The former Editor-tab source picker and Append controls are replaced by this shared-checkbox action, not an additional multi-select UI.

## Author advanced path operations

For an eligible interior main node, the wait inspector can apply the established current-FTS operation encodings:

- wait until an absolute `HH:MM` (`3HHMM`),
- uncouple and keep a number of cars from the front or rear, then wait (`4NNSS` / `5NNSS`),
- join/split (`60001`),
- request permission to pass a red signal (`60002`), and
- blow the horn for 1–11 seconds (`60011`–`60021`, with 11 using the American sequence).

Toolbox validates the parameters and keeps endpoint, junction, passing-interior and combined wait/reversal safeguards. The native model stores an explicit operation type plus typed duration, time-of-day, car-count and keep-rear fields. `PathWaitOperationCodec` in the Runtime layer translates legacy imported/runtime integers at the compatibility boundary; `PathNodeWaitInfo` has no persisted or computed `WaitTime` property. Unrecognized payloads remain preserved through typed unknown-operation data. Imported unknown values remain preservable and clearable, but are not silently rewritten. These encodings describe the current FTS/Open Rails-derived consumer behavior; the page does not claim universal original-MSTS operation semantics. Whole-path Reverse and saved-path Combine still refuse advanced encoded operations. The functionality was interactively accepted on 21 November 2026; simplifying the current inspector layout is tracked as later UI cleanup.

## Reverse a path with basic waits

Open a complete main-only path and choose **Path actions > Reverse Path**. Ordinary interior waits of 1 to 29,999 seconds remain at the same track locations with their durations unchanged; their traversal order reverses with the path. Endpoint labels swap, while path identity and other metadata remain unchanged. The command preserves View/Edit mode, records one undo step and does not save automatically. Use **Save As** to retain the original saved path as a separate file.

Toolbox enables reversal only when it can prove the exact opposite track traversal and both directions pass normal materialization and Simulator event validation. Waits at endpoints or junctions, reversal markers, passing branches, advanced encoded operations and ambiguous or unprovable routes remain unsupported. Refusal leaves the path and its history unchanged. Combine Paths independently supports the same bounded basic-interior-wait subset, not advanced encoded operations.

Automated checks cover wait preservation, undo/redo, native Save/reopen and exact directional wait offsets in Simulator startup. The user confirmed manual desktop completion of the bounded basic-wait reversal workflow on 21 November 2026, separately from the accepted Combine workflow.

## Pending documentation

This page should grow into the canonical reference for:

- the main views and what each one is for,
- how route and path inspection works,
- how Dispatcher-related functionality overlaps with Toolbox,
- and which editing scenarios are already supported versus still planned.

See [[Documentation Status|Documentation-Status]] for the current priority level.
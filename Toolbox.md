# Toolbox

Toolbox is the editor- and inspection-oriented companion application for FreeTrainSimulator. Historical news posts may still refer to earlier TrackViewer work; that effort evolved into the current Toolbox direction.

## Current coverage

Toolbox uses resolver-backed anchors rather than legacy manual node-by-node path editing. Paths are stored as native FTS models; direct legacy `.pat` authoring is outside this workflow. Historical context and screenshots remain in [[News Archive 2023|News-Archive_2023]] and [[News Archive 2022|News-Archive_2022]].

## Compare and combine saved paths

1. Load a route and open the **Paths** tab. Use the existing **Compare** checkboxes to display saved paths independently of the active editor path. Up to six saved overlays are supported.
2. Check exactly two saved paths and wait for their saved baselines to finish loading. No active path is required; unsaved editor changes are not used as Combine inputs.
3. Choose **Path actions > Combine Paths**. The menu remains visible but is disabled for zero, one, or three or more checked paths, or while the editor is busy.
4. Toolbox resolves a connecting span, trying reversal of either input. Exactly one viable, non-overlapping join orientation must remain; unconnectable or multiple-orientation results are refused rather than guessed. Equal-cost alternatives within that connecting span remain available for normal route-candidate preview and acceptance; every alternative must avoid overlap with the rest of the path.
5. While preparation runs, **Path actions > Cancel combining paths** cancels it. Changing the checked inputs or editing/switching the active path cannot commit stale work.
6. Success opens a new unsaved path in view mode with fresh history; it does not start interactive editing automatically. Unsaved edits to an outgoing saved path are retained in the Paths list for reselection, just as with ordinary New/path switching. Both saved inputs and the checked comparison overlays remain unchanged. Save the result under a new identity, then unload/reopen it to use the persisted combined route. Use **Continue Path** explicitly if you want to extend it further.

Both inputs must be complete event-free main paths in the current route; events and passing branches are not supported by this bounded workflow. Refused or unreadable inputs leave the active model/history unchanged and provide retry guidance. Automated WPF menu/checkbox, session and native save/reopen checks cover this workflow; representative desktop/native-map acceptance remains pending. The former Editor-tab source picker and Append controls are replaced by this shared-checkbox action, not an additional multi-select UI.

## Pending documentation

This page should grow into the canonical reference for:

- the main views and what each one is for,
- how route and path inspection works,
- how Dispatcher-related functionality overlaps with Toolbox,
- and which editing scenarios are already supported versus still planned.

See [[Documentation Status|Documentation-Status]] for the current priority level.
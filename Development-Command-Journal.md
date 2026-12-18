# Single-player command journal

The initial CommandLog refactor is complete. Journaling runs quietly by default in eligible new single-player Explore, Explore in Activity Mode, and authored Activity runs. No launch switch or manual segment step is required. Recording startup or capture failures are reported without blocking driving or standalone saves. Explore uses the journal as its only new replay history once recording starts successfully. Authored Activities still write legacy replay alongside player journaling; existing legacy replays remain readable. See [Content Storage](Content-Storage) for player workflows and [Simulator Verifier](Development-Simulator-Verifier) for validation.

## Agreed replay and recovery contract

| Action | Guarantee |
| --- | --- |
| **F2 / Resume** | A pinned save is a standalone snapshot. It remains resumable and exportable without the journal, an index, or another save. Capture the snapshot and admit the marker at one updater boundary, but publish the snapshot without waiting for journal durability. Publish the exact link only after the marker is committed and bound to the saved bytes. |
| **Replay** | Apply recorded operations to their intended targets in native update order, including same-clock inputs. A bound marker identifies an exact position in history, not equivalent world state. |
| **Recover** | Reconstruct from a validated compatible baseline using committed history and the ten-second exclusive rewind. Reject missing or corrupt required history and unsafe targets; do not silently substitute another replay source or snapshot. A later gap does not invalidate an earlier marker whose required history is intact. |
| **Exact Continue** | Restore a verified clean-close snapshot for eligible Explore modes without replay. It is not crash recovery. |

- **Authored Activities with AI traffic:** Record the original player's supported actions; local Replay from Start is best effort and warns that AI trains and signals may differ. These journals are not eligible for crash Recover. Existing eligible no-traffic Recover remains. Standalone F2 is the fallback; active-traffic fidelity is not claimed.
- **Driver inputs and environmental effects:** Record accepted logical actions and stable targets. Stop and report an unsupported accepted mutation rather than leave misleading history. For environmental variability, prefer recording effective outcomes at the native step, or record an ordered fidelity limitation where supported and continue capture. A known limitation must not pass strict state verification as an exact match.
- **Ownership and storage:** CommandLog coordinates commands and takeover; prefer composition for state-owning replay components. Menu discovers checkpoint metadata, while ActivityRunner validates bindings and history at launch. Rollover is automatic and separate from retained snapshot/handoff limits. Session leases exclude active writers from discovery. Recovery Trash was removed; preview data was left untouched, pinned-save Trash remains, and there is no automatic journal purge or pruning.
- **Implementation boundaries:** Journal logical driving commands, not device polling or mappings. Keep operation payloads separate from replay/journal framing, and keep capture and restore in the simulator subsystem that owns the state. Append fields to version-tolerant sequential MemoryPack payloads rather than reordering existing fields.

## Follow-up work

| Area | Remaining work |
| --- | --- |
| **Player command coverage** | Motion of moving tables; indexed custom train-control inputs; freight and containers; broader coupling, routing and Manual/Auto transitions; wider cruise/MPC, brake, power, and scripted-stock variants. Add native action/target checks at a marker and after the next update. Validate physical RailDriver separately from logical brake requests. |
| **AI and driving modes** | Revisit recording AI decisions, reservations, and signals after the AI refactor. Verify active meets and scheduled transitions before broadening traffic Recover. Extend authored task/popup and checkpoint coverage separately; do not infer Timetable or multiplayer support from single-player Explore. |
| **Environmental fidelity** | Extend bounded weather and slippery-track outcome capture to more stock and conditions. Revisit scripted weather, randomization, and temporary speed state gates in capture and restore together. Validate sustained moving runs across more stock and routes. |
| **Long runs and restore** | Measure replay/restart time, disk use, and picker scan cost on longer moving runs. Broaden the opt-in interim recovery checkpoint pilot or continue/portable workflows only with complete-state and suffix replay evidence. An ordinary F2 save or marker digest is not a recovery anchor. Consider retention only if needed and preserve promised replay history and the recovery window. |
| **Deferred architecture** | Native save-state redesign and multiplayer protocol alignment are separate projects, not requirements for this cutover. |

Native and disposable desktop checks covered bounded Explore save, replay, recovery, and takeover workflows. Authored checks covered common cab, power, and brake inputs and bound marker replay with and without scheduled traffic; they did not demonstrate active AI fidelity, physical RailDriver, or complete stock and route parity. Treat these limits as follow-up, not reasons to reintroduce opt-in journaling.

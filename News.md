# News

This page is the active news feed. Keep recent updates here, and move older items into the yearly archive pages once the feed starts to grow.

## Current updates

### [2025-01-28] Configuration Profiles

Announced just a short while ago, the implementation of configuration profiles is now completed and available in developer update channel, a new pre-release version will be provided shortly.  
All settings, typically configured as part of the Menu application and the various Option pages there, are now stored as part of a configuration profile, where different profiles could be created and configured independently from each other, as well existing profiles be cloned.

[[Read more...|Profiles]]

### [2025-01-08] Setting Profiles and new Content storage formats

What started as an effort to bring editing capabilities for Train-Paths to the toolbox, looks like ending up in a larger refactoring of some fundamentals of FreeTrainSimulator and underlying content file formats and internal storage options.

[[Read more...|Content-Storage]]

### [2024-06-22] New GameSave Format

A new format is adapted internally both to store game state such as for Save States, but also used for online multiplayer games. This ensure better, type-safe handling in save and restore (or send and receive for multiplayer), and should allow for perpetually valid save states going forward.
Since implementation affected large areas of the source code, some minor inconsistencies may still occur which will need to be resolved over time.

The new state format should also pave the path to disect Dispatcher Viewer from the running Simulator (ActivityRunner), to have Dispatcher Viewer a standalone application which could connect to an online game, or the locally running simulator.

## Archives

- [[News Archive 2023|News-Archive_2023]]
- [[News Archive 2022|News-Archive_2022]]
- [[News Archive 2021|News-Archive_2021]]

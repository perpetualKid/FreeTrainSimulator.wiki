# User Setting Profiles

Setting Profiles are a new feature, starting to become available from FreeTrainSimulator 2.0.0 and newer versions.

Profiles allow to customize configuration and settings for different requirements and environments. While traditionally, application settings were global, and are affecting all sessions of the game play in the same way, using profiles allows to easily setup and switch between different environment configurations. Each profile has it's own configuration settings, also content selections are persisted individually with each profile.  

This allows to setup multiple different environments, such as different simulator settings related to different eras (ie. steam vs electric locomotives), testing different graphic resolutions, or even have profiles using different languages.  

Profile settings, as all other application data produced by FreeTrainSimulator, are no longer stored in Windows registry, but in the user's application data folder (typically C:\Users\USERNAME\AppData\Roaming\Free Train Simulator). This allows to have as many profiles in parallel as there is storage space, and also decouples from Windows-proprietary registry storage.

## Note (as of 2025-01-08)

Currently, profiles capture the selections made on the Menu mainform, such as selected content folder, route, activity/timetable, consist and related. While this is the first step in a larger effort to optimize the content structure, all application settings will be migrated to use the profile structure. These changes will rollout over time as they are implemented.

## Profile Handling

Profiles are available with no further action required to get started. Opening the Menu-application, profile selections are available via a toolbar in the header section.  

A "Default" profile will always be available/created, if no other profiles are configured. Each profile will (unless [cloned](#duplicate-clone) from another profile), start with default settings and selections.  

![Profiles Header in Menu application](./media/MenuProfilesHeader.png)

Once there are multiple profiles creates, users can easily switch between them, and each profile will load the relevant settings configured for this profile.

![Profiles Selecton in Menu application](./media/MenuProfilesSelection.png)

### Create

To create another profile, hit the "Create Profile" button just next to the profile selection box.

![Create New Profile in Menu application](./media/MenuProfilesCreate.png)

The profile selection box will turn into an editable control, allowing to input the name for the target profile. When don, hit the "Accept" button to create and save a new profile with default settings. The new profile will be selected immediately.

![Provide Profile Name in Menu application](./media/MenuProfilesCreateName.png)

If the name of an already existing profile is entered, no new profile is created and the existing profile will be loaded and switched to instead.

### Duplicate (Clone)

Cloning a profile works similar to [creating](#create) a new profile, however it will copy all settings from the currently selected profile instead of using default settings. This is in particular helpful to test variations of configurations and settings, allowing to quickly change between them and keep track of consist environment options.

![Clone Existing Profile in Menu application](./media/MenuProfilesClone.png)

### Delete

Deleting a profile will remove all stored settings for the currently selected profile, and switch to the first available profile. If all profiles are deleted, there will always be a default profile created to ensure operations.

![Delete Profile in Menu application](./media/MenuProfilesDelete.png)

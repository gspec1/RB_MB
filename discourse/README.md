# Community Forum - Phase 0 MVP

This repository contains the configuration assets and a custom theme for a modern, community-first forum based on Discourse. It includes an automated script to perform the initial setup for the Phase 0 MVP.

## Project Structure

-   `/theme/modern_minimal/`: Contains the custom 'Modern Minimal' theme for the forum.
-   `/config/categories.json`: A JSON file defining the five seed categories for the forum.
-   `/bin/setup.sh`: An automated setup script that configures the forum via the Discourse API.

---

## Automated MVP Setup Instructions

This guide explains how to use the `setup.sh` script to configure your new Discourse instance.

### Prerequisites

1.  **A running Discourse Instance:** You must have a working Discourse forum installed and running. Follow the [official installation guide](https://github.com/discourse/discourse/blob/main/docs/INSTALL.md) if you haven't already.
2.  **Dependencies:** The setup script requires `curl` and `jq` to be installed on the machine where you run it.
3.  **Admin Access:** You must be an administrator on the Discourse instance.

### Step 1: Generate a Discourse API Key

The setup script needs an API key to authenticate with your Discourse instance.

1.  Log in to your Discourse forum as an administrator.
2.  Go to `Admin` -> `API` -> `Keys`.
3.  Click `+ New API Key`.
4.  Give it a description (e.g., "MVP Setup Script").
5.  Set the **User Level** to `All Users`.
6.  Set the **Scope** to `Global Key (all permissions)`. **Important:** This provides full access. Be sure to store this key securely.
7.  Click `Save`. Copy the generated API key.

### Step 2: Run the Setup Script

1.  Clone this repository to your local machine.
2.  Navigate into the `discourse` directory.
3.  Make the script executable (if it isn't already): `chmod +x bin/setup.sh`
4.  Run the script using your forum's URL, your API key, and your admin username as environment variables:

```bash
DISCOURSE_URL="https://your.forum.com" \
DISCOURSE_API_KEY="your_api_key_from_step_1" \
DISCOURSE_API_USERNAME="your_admin_username" \
./bin/setup.sh
```

The script will now connect to your Discourse instance and perform the following actions:
-   Enable "Invite Only" mode.
-   Create the five seed categories defined in `config/categories.json`.

### Step 3: Manual Setup Steps

The following steps must still be performed manually in the Discourse admin panel:

1.  **Install the Theme:**
    -   Go to `Customize` -> `Themes`.
    -   Click `Install` -> `From a git repository`.
    -   Use the URL of this repository to install the `modern_minimal` theme.
    -   Activate the theme.

2.  **Install the 'Solved' Plugin:**
    -   Follow the standard plugin installation guide to add the `discourse-solved` plugin. The repository is `https://github.com/discourse/discourse-solved`.
    -   Enable the plugin in your site settings.

Once these steps are complete, your forum will be fully configured for the Phase 0 MVP.

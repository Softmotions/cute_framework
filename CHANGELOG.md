# Changelog

## Unreleased

- SDL_GPU texture region uploads/copies that reach past the texture are skipped,
  rather than issuing invalid copy commands that stall Vulkan fence waits.
- Fixed a blank window after restoring a minimized app. Cute now clears stale
  minimized and maximized flags as the window changes state.
- Autark now relinks the test executable when the framework library changes.

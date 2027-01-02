# Experimental logs

## F8 experimental snapshots
Press F8 at any time in the running character lab to immediately write a new timestamped JSON snapshot into the experimental worktree root `logs/` directory. Includes current appearance (even unsaved), character record when valid, identity, pose, camera, FPS and all 19 region transforms and local box sizes. Each press creates a separate file; holding the key does not repeat. No continuous recording or upload. Generated JSON is ignored by Git. The directory is relative to the Godot source project, not the shell working directory. This is a source-only checkpoint; runtime acceptance is pending. In observation mode the terminal prints the full path.

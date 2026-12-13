extends Node
@warning_ignore_start("unused_signal")

signal jumpupdate # emitted whenever the player jumps/dashes (used by UI)
# game state and player
signal respawnPress
signal spawnPlayer(pos : Vector2) # spawn the player on the current checkpoint
signal levelwin # emitted when the player reaches the goal
signal death # emitted when the player dies (takes damage)
# used by UI to stop input during cutscenes
signal pausePlayer(gravity: bool)
signal resumePlayer
# switching camera position during cutscenes
signal camtarget(target : Node2D)
# for updating settings (volume)
signal updateSettings
# for controlling music flow
signal resetMusic
signal resumeMusic
signal stopMusic

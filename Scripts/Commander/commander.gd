class_name Commander
extends Node2D

@warning_ignore("unused_signal")
signal fire()

## The tank this commander controls
var tank: Tank
## The turret this commander controls (passed to gunner when present)
var turret: Turret

## Drive input (x = steer, y = speed)
var tank_input := Vector2()
## Where the commander wants to aim from gunner
var commander_target := Vector2()

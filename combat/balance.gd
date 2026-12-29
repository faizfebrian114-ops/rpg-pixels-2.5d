extends RefCounted

const HP = 100
const MAX_SP = 100.0
const RUN_DRAIN = 22.0
const GUARD_DRAIN = 6.0
const GUARD_HIT = 16.0
const REGEN = 29.0
const ROLL_COST = 25.0
const ROLL_TIME = 0.36
const ROLL_DISTANCE = 88.0
const BUFFER = 0.12
const EVADE_START = 0.033
const CANCEL = 0.64
const INVULNERABLE = 0.18
const POTION = 40
const CHARGES = 3
const RESPAWN = 1.7
# Each tuple is wind-up, active time and recovery in seconds.
const SWINGS = [Vector3(0.10,0.13,0.20),Vector3(0.09,0.14,0.21),Vector3(0.17,0.16,0.37)]
const BLADE = 20
const REACH = 46.0
const FOES = {
	"bone": {hp=60, damage=15, speed=77, reach=39, trigger=42, timing=Vector3(0.52,0.15,0.68)},
	"wolf": {hp=40, damage=10, speed=147, reach=27, trigger=101, timing=Vector3(0.39,0.22,0.82)},
	"dummy": {hp=200, damage=0, speed=0, reach=0, trigger=0, timing=Vector3.ZERO}
}
const NOTICE = 210
const LEASH = 305

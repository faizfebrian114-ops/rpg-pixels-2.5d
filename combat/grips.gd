extends RefCounted
# Local pixel coordinates relative to Body center. xy = right fist, zw = left.
# Rows S SE E NE N NW W SW, matching the walk atlas columns.
const REST = [
	Vector4(-8,6,8,6),Vector4(-6,5,7,1),Vector4(-1,6,5,1),Vector4(-2,5,4,1),
	Vector4(8,6,-8,6),Vector4(6,4,-4,5),Vector4(-4,3,1,6),Vector4(-7,2,5,5)]
const STEP = [0,0,1,0,-1,0]
# Right fist horizontal positions on the old strike sheet, indexed by row and phase.
const LEGACY = [
	[-8,-7,-7,-8,-8,-8,-8,-8],[-7,-7,-7,-7,-7,-5,-5,-7],
	[-2,-7,-7,-2,-2,0,0,-2],[-2,-2,-2,-2,-2,8,8,-2],
	[8,-2,-2,8,8,6,6,8],[6,6,6,6,6,-4,-4,6],
	[-4,6,6,-4,-4,-4,-4,-4],[-7,-7,-7,-7,-7,-8,-8,-7]]
const EAST_HANDS = [
	Vector4(-1,7,6,3), Vector4(1,7,6,5), Vector4(-3,8,8,7),
	Vector4(-10,-3,10,4), Vector4(10,1,5,2), Vector4(15,0,1,3),
	Vector4(18,-1,6,5), Vector4(19,0,6,6), Vector4(16,2,6,7),
	Vector4(7,2,12,4), Vector4(6,2,9,5), Vector4(0,7,8,2),
	Vector4(3,1,8,3), Vector4(0,8,9,2), Vector4(0,13,8,7),
	Vector4(-9,7,-3,5), Vector4(-3,15,-12,15), Vector4(-7,10,12,7),
	Vector4(14,0,5,4), Vector4(15,-5,8,2), Vector4(17,-4,7,3),
	Vector4(15,3,7,6), Vector4(4,12,13,7), Vector4(2,1,7,1),
	Vector4(2,2,8,3), Vector4(-7,-3,7,2), Vector4(-5,-10,10,2),
	Vector4(-6,-15,11,3), Vector4(-11,-14,11,2), Vector4(-7,-15,10,1),
	Vector4(-2,-13,11,4), Vector4(12,5,11,9), Vector4(15,17,11,13),
	Vector4(9,11,12,7), Vector4(3,8,11,3), Vector4(-2,6,8,2),
]
# Screen angles measured clockwise from east.
const ANGLE = [
	[-38,-59,-96,-128,-77,-25,1,26,56,40,0,-38],
	[-38,8,30,62,54,28,10,-17,-47,-27,8,-38],
	[-38,-77,-108,-129,-146,-142,-91,-21,6,24,8,-38]]
const LIFT = [0,1,0,-1,0,1,0,-1]

static func stride(dir: int, phase: int) -> Vector4:
	var step: int = STEP[phase]
	return REST[dir]+Vector4(step,LIFT[dir]*step,-step,-LIFT[dir]*step)

static func legacy(dir: int, phase: int) -> Vector4:
	var hands: Vector4 = REST[dir]
	hands.x = LEGACY[dir][phase]
	hands.y -= [0,1,1,0,0,2,2,0][phase]
	return hands

class_name Unit
extends RefCounted
## One unit, wall or tower on the lane. Plain state; Battle owns all rules.
##
## States (Battle._tick_* sets them):
##   march  -> attack (enemy in range) | hold (healer: enemy in range) | explode (bomber: enemy in range)
##   attack -> march (no enemy in range)
##   to_mine -> dig -> to_base -> to_mine   (worker loop; any -> build when ordered, build -> to_mine)
##   explode -> dead (fuse ends)
##   any -> dead (health 0), dead -> removed after death_time

var id: int
var type: String            ## units.csv or structures.csv id
var is_structure := false
var side: int               ## 0 = you (walks +x), 1 = enemy (walks -x). Only Battle.change_side writes it.
var original_side: int
var pos: float              ## feet along the lane
var hp: float
var max_hp: float
var alive := true
var dying := 0.0            ## seconds of death animation left
var state := "march"
var attack_timer := 0.0
var work_timer := 0.0
var cooldowns := {}         ## ability id -> seconds left
var buffs := {}             ## ability id -> seconds left
var poison_dps := 0.0
var is_clone := false
var has_cloned := false
var turned := false
var bag := 0
var digs := 0
var build_type := ""
var build_paid := 0

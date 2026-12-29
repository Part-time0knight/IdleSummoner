class_name TeamSlotDto
extends RefCounted

## Слот поля: саммонер, пет или пустое место с «+». Числа и флаги приходят из модели.

var occupied: bool = false
var instance_id: int = 0
var selected: bool = false
var star_count: int = 0
var sheet: SpriteSheetRef
var is_summoner: bool = false
var show_plus: bool = false
var can_upgrade: bool = false

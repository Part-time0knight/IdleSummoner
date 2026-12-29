class_name HeroArtCatalog
extends Resource

## Спрайты трёх ГГ. Идентичность листов задана дизайнером.

@export var khiara: SpriteSheetRef
@export var quixote: SpriteSheetRef
@export var sly_fox: SpriteSheetRef


func by_id(hero_id: StringName) -> SpriteSheetRef:
	match hero_id:
		&"khiara":
			return khiara
		&"quixote":
			return quixote
		&"sly_fox":
			return sly_fox
		_:
			return null

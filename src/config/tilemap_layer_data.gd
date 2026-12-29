class_name TilemapLayerData
extends RefCounted

## Слой карты: все клетки, включая пустые.

var id: String = ""
var display_name: String = ""
var order: int = 0
var visible: bool = true
var cells: Array[TilemapCellData] = []

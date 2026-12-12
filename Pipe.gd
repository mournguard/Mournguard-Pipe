class_name Pipe

signal value_changed(new_value: float)

var couplings: Array[Pipe]
var priority: int = 0
var base: Variant:
	set(v):
		base = v
		_dirty = true
var value: Variant:
	get:
		if _dirty or not value:
			value = _fill(base)
			if min_zero: value = max(value, 0)
			value_changed.emit(value)
			_dirty = false
		return value
var min_zero: bool

var _dirty: bool = true

func _init(_base: Variant = 0, _min_zero: bool = true) -> void:
	base = _base
	min_zero = _min_zero
	flush()

func _fill(start_value: Variant) -> Variant:
	couplings.sort_custom(func(a: Pipe, b: Pipe) -> bool: return a.priority < b.priority)
	for i in range(couplings.size()):
		var c: Pipe = couplings[i]
		if c.couplings.size():
			var b: Variant = c.base
			var group: Variant = c._fill(c.base)
			c.base = group
			start_value = c.effect(start_value)
			c.base = b
		else:
			start_value = c.effect(start_value)
	return start_value

func effect(_value: Variant) -> Variant: return _value

func flush() -> void:
	for c in couplings:
		c.free()
	couplings = []
	_dirty = true

func add(coupling: Pipe) -> bool:
	if couplings.find(coupling) == -1: return false
	couplings.push_back(coupling)
	_dirty = true
	return true

func remove(coupling: Pipe) -> bool:
	var index := couplings.find(coupling)
	if index != -1:
		couplings.remove_at(index)
	_dirty = true
	return index != -1

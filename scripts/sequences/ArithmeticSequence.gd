# ArithmeticSequence.gd - FINAL GOLD STANDARD VERSION
# Contains self-contained logic for atomic symbol display.
extends BaseSequence
class_name ArithmeticSequence

# --- Atomic Symbol Logic ---
const ATOMIC_SYMBOLS = [
	"",
	"H", "He",
	"Li", "Be", "B", "C", "N", "O", "F", "Ne",
	"Na", "Mg", "Al", "Si", "P", "S", "Cl", "Ar",
	"K", "Ca", "Sc", "Ti", "V", "Cr", "Mn", "Fe", "Co", "Ni", "Cu", "Zn",
	"Ga", "Ge", "As", "Se", "Br", "Kr",
	"Rb", "Sr", "Y", "Zr", "Nb", "Mo", "Tc", "Ru", "Rh", "Pd", "Ag", "Cd",
	"In", "Sn", "Sb", "Te", "I", "Xe",
	"Cs", "Ba", "La", "Ce", "Pr", "Nd", "Pm", "Sm", "Eu", "Gd", "Tb", "Dy",
	"Ho", "Er", "Tm", "Yb", "Lu",
	"Hf", "Ta", "W", "Re", "Os", "Ir", "Pt", "Au", "Hg",
	"Tl", "Pb", "Bi", "Po", "At", "Rn",
	"Fr", "Ra", "Ac", "Th", "Pa", "U", "Np", "Pu", "Am", "Cm", "Bk", "Cf",
	"Es", "Fm", "Md", "No", "Lr",
	"Rf", "Db", "Sg", "Bh", "Hs", "Mt", "Ds", "Rg", "Cn",
	"Nh", "Fl", "Mc", "Lv", "Ts", "Og"
]

var _start_value: int
var _step: int

func initialize(config: Dictionary):
	var preview_array = config.get("preview", [0])
	if preview_array.is_empty():
		_start_value = 0
	else:
		_start_value = preview_array[0]

	_step = config.get("step", 1)
	super.initialize(config)

func _calculate_value_at_index(index: int) -> int:
	return _start_value + (index * _step)

# THIS IS THE NEW FUNCTION that provides special text formatting.
func get_display_text_for_value(value: int) -> String:
	var format = _config.get("displayFormat", "number")
	
	if format == "atomic":
		if value > 0 and value < ATOMIC_SYMBOLS.size():
			var symbol = ATOMIC_SYMBOLS[value]
			#return str(value) + symbol
			return symbol
			
	# Fallback for non-atomic formats or if the symbol isn't found.
	return str(value)

func get_rule_text() -> String:
	if _step >= 0:
		return "Arithmetic Progression: +%d" % _step
	else:
		return "Arithmetic Progression: %d" % _step

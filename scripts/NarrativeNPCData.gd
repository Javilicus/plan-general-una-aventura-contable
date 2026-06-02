extends Node

static var profiles = {
	"don_emilio": {
		"name": "Don Emilio",
		"desire": "Proteger el pueblo y honrar a su mujer fallecida",
		"fear": "Morir sin haber hablado",
		"relation_to_player": "Cuñado de tu abuelo (marido de su hermana). Te acoge por lealtad familiar.",
		"arc_start": "Cálido, paternal, protector",
		"arc_end": "Valiente, decide hablar, supera el miedo",
		"conflicts": ["sara", "antonio"]
	},
	"antonio": {
		"name": "Antonio Gómez",
		"desire": "Salvar el museo, ser recordado como mecenas cultural",
		"fear": "Perder el museo, que su legado sea un fraude",
		"relation_to_player": "Cliente. Tu abuelo trabajó con él. Sospechoso de su desaparición.",
		"arc_start": "Culto, controlado, midiendo al jugador",
		"arc_end": "Revela su vulnerabilidad, duda de sí mismo",
		"conflicts": ["carlos", "don_emilio"]
	},
	"carlos": {
		"name": "Carlos",
		"desire": "Proteger a Antonio a toda costa",
		"fear": "Perder a su hermano, cargar con la culpa solo",
		"relation_to_player": "Cliente. Hermano de Antonio. Manipulador carismático.",
		"arc_start": "Carismático, campechano, siempre animado",
		"arc_end": "Revela el coste de su lealtad, se rompe por dentro",
		"conflicts": ["julia", "antonio"]
	},
	"rosa": {
		"name": "Rosa Moreno",
		"desire": "Mantener su cafetería y proteger a sus empleados (Javier, Pilar, Manuel)",
		"fear": "Que su gente pierda el trabajo por decisiones ajenas",
		"relation_to_player": "Cliente. Primera aliada tras Don Emilio.",
		"arc_start": "Cálida, habladora, un poco caótica",
		"arc_end": "Decidida, solidaria, apoyo firme",
		"conflicts": ["sara"]
	},
	"sandra": {
		"name": "Sandra López",
		"desire": "Que su gimnasio sea viable y justo",
		"fear": "Ser cómplice sin saberlo",
		"relation_to_player": "Cliente. Descubre las transferencias. Apoya a Sara, no lidera.",
		"arc_start": "Fuerte, práctica, preocupada",
		"arc_end": "Apoya a Sara, acepta no ser la líder",
		"conflicts": ["roberto"]
	},
	"sara": {
		"name": "Sara",
		"desire": "Ser una pastelera perfecta y confiable. Luego: proteger al pueblo.",
		"fear": "Que su reputación se destruya. Luego: no estar a la altura como líder.",
		"relation_to_player": "Cliente. Quinto protagonista. Líder de la oposición en sem 12.",
		"arc_start": "Dulce, entusiasta, observadora",
		"arc_end": "Férrea, organizada, líder del pueblo",
		"conflicts": ["don_emilio", "rosa"]
	},
	"roberto": {
		"name": "Roberto",
		"desire": "Que su sistema sea perfecto y fiable",
		"fear": "Haber sido manipulado sin darse cuenta",
		"relation_to_player": "Cliente. Aliado técnico. Víctima del hackeo.",
		"arc_start": "Metódico, orgulloso, confía en sus datos",
		"arc_end": "Herido pero lúcido, sabe que lo usaron",
		"conflicts": ["sandra", "carlos"]
	},
	"julia": {
		"name": "Julia",
		"desire": "Mantener la armonía y la música en el pueblo",
		"fear": "Perder clientes, que el pueblo se rompa",
		"relation_to_player": "Cliente. Testigo de Carlos. Guardó la nota del abuelo.",
		"arc_start": "Poética, observadora, cautelosa",
		"arc_end": "Lúcida, sabe que el director desafina desde siempre",
		"conflicts": ["carlos"]
	},
	"laura": {
		"name": "Laura",
		"desire": "Integrarse, construir un hogar, pertenecer",
		"fear": "Que su restaurante se base en una mentira",
		"relation_to_player": "Cliente. Mestiza (mitad japonesa, mitad española).",
		"arc_start": "Resiliente, abierta, confiada",
		"arc_end": "Decide entre seguridad y verdad",
		"conflicts": ["sra_chen"]
	},
	"sra_chen": {
		"name": "Sra. Chen",
		"desire": "Proteger su honor y el sustento de su familia en China",
		"fear": "Que su familia pague por errores de otros",
		"relation_to_player": "Cliente. Su negocio es fachada del fraude EXPORT.",
		"arc_start": "Digna, formal, treinta años sin problemas",
		"arc_end": "Sabia, activa, se niega a ser silencio",
		"conflicts": ["laura"]
	},
	"hector_laura": {
		"name": "Héctor y Natalia",
		"desire": "Construir algo propio en el pueblo",
		"fear": "Tener que irse, rendirse, volver a la ciudad",
		"relation_to_player": "Clientes. Detectives digitales. Deciden quedarse.",
		"arc_start": "Técnicos, analíticos, data-driven",
		"arc_end": "Comprometidos, eligen pertenencia",
		"conflicts": []
	}
}

static func get_profile(npc_id: String) -> Dictionary:
	return profiles.get(npc_id, {})

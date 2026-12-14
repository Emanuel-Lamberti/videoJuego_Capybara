extends RefCounted

# Each surface is painted level so the visual edge matches the collision plane.
const TEXTURES := {
	&"pampa": preload("res://scenery/ground/pampa.png"),
	&"litoral": preload("res://scenery/ground/litoral.png"),
	&"chaco": preload("res://scenery/ground/chaco.png"),
	&"selva": preload("res://scenery/ground/selva.png"),
	&"serrano": preload("res://scenery/ground/serrano.png"),
	&"estepa": preload("res://scenery/ground/estepa.png"),
	&"costa": preload("res://scenery/ground/costa.png"),
	&"urbano": preload("res://scenery/ground/urbano.png"),
}

# In route order. Subtle local tints preserve the illustrated detail.
const BY_PROVINCE := [
	[&"pampa", Color("f4eee5")], # Buenos Aires
	[&"serrano", Color("fff4e6")], # Catamarca
	[&"chaco", Color("ffeadd")], # Chaco
	[&"costa", Color("e9e8e5")], # Chubut
	[&"serrano", Color("ececeb")], # Córdoba
	[&"litoral", Color("e3e6d7")], # Corrientes
	[&"pampa", Color("eee9d6")], # Entre Ríos
	[&"litoral", Color("e1e2d4")], # Formosa
	[&"serrano", Color("ffeadb")], # Jujuy
	[&"pampa", Color("fff6e5")], # La Pampa
	[&"chaco", Color("ffe8db")], # La Rioja
	[&"serrano", Color("f5eadb")], # Mendoza
	[&"selva", Color.WHITE], # Misiones
	[&"estepa", Color("e2e4e2")], # Neuquén
	[&"estepa", Color("eee8df")], # Río Negro
	[&"serrano", Color("fff2dd")], # Salta
	[&"serrano", Color("fbf1e3")], # San Juan
	[&"chaco", Color("f2e2d2")], # San Luis
	[&"estepa", Color("ebeaf0")], # Santa Cruz
	[&"litoral", Color("f0e8db")], # Santa Fe
	[&"chaco", Color("ffedd6")], # Santiago del Estero
	[&"estepa", Color("e3e7e8")], # Tierra del Fuego
	[&"selva", Color("e9eddb")], # Tucumán
	[&"urbano", Color("e4e8ed")], # CABA
]

static func texture_for(region: int) -> Texture2D:
	return TEXTURES[BY_PROVINCE[region][0]]

static func tint_for(region: int) -> Color:
	return BY_PROVINCE[region][1]

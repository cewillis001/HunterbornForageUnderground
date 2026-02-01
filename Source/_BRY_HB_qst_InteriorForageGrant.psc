Scriptname _BRY_HB_qst_InteriorForageGrant extends Quest

_DS_HB_Globals Property dsGlobals Auto
Actor Property PlayerRef Auto
Spell Property InteriorForageSpell Auto

bool lastEnabled = False

Event OnInit()
	UpdateSpellState()
	RegisterForSingleUpdate(5.0)
EndEvent

Event OnPlayerLoadGame()
	UpdateSpellState()
	RegisterForSingleUpdate(5.0)
EndEvent

Event OnUpdate()
	UpdateSpellState()
	RegisterForSingleUpdate(5.0)
EndEvent

Function UpdateSpellState()
	bool enabled = dsGlobals.gEnableForaging
	If (enabled != lastEnabled)
		If enabled
			PlayerRef.AddSpell(InteriorForageSpell)
		Else
			PlayerRef.RemoveSpell(InteriorForageSpell)
		EndIf
		lastEnabled = enabled
	EndIf
EndFunction

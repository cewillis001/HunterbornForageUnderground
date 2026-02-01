Scriptname _BRY_HB_mgef_UndergroundForage extends activemagiceffect

_DS_HB_Globals Property dsGlobals Auto
_DS_HB_Actions Property dsActions Auto
_DS_HB_Player Property dsPlayer Auto
_DS_HB_Animals Property dsAnimals Auto
_DS_HB_Tracks_Finder Property dsTracksFinder Auto

Actor Property PlayerRef Auto

Spell Property spelRegionDetect Auto
MagicEffect Property mgefForager Auto
MagicEffect Property mgefTracker Auto

int[] Property ForageRollModifiers Auto
int Property ForageRollModifier_Cave Auto
int Property ForageRollModifier_Dwemer Auto

FormList Property flForageAnything Auto
LeveledItem Property liForageAnything_Cave Auto
LeveledItem Property liForageAnything_Dwemer Auto

LeveledItem Property liForageFirewood Auto
LeveledItem Property liForageFirewood_Cave Auto
LeveledItem Property liForageFirewood_Dwemer Auto

LeveledItem Property liForageBones Auto
LeveledItem Property liForageBones_Superior Auto
LeveledItem Property liForageBones_Cave Auto
LeveledItem Property liForageBones_Cave_Superior Auto
LeveledItem Property liForageBones_Dwemer Auto
LeveledItem Property liForageBones_Dwemer_Superior Auto

LeveledItem Property liForageEdibles Auto
LeveledItem Property liForageEdibles_Superior Auto
LeveledItem Property liForageEdibles_Cave Auto
LeveledItem Property liForageEdibles_Cave_Superior Auto
LeveledItem Property liForageEdibles_Dwemer Auto
LeveledItem Property liForageEdibles_Dwemer_Superior Auto

FormList Property flForageIngredients Auto
FormList Property flForageIngredients_Superior Auto
LeveledItem Property liForageIngredients_Cave Auto
LeveledItem Property liForageIngredients_Cave_Superior Auto
LeveledItem Property liForageIngredients_Dwemer Auto
LeveledItem Property liForageIngredients_Dwemer_Superior Auto

MiscObject Property moSharpRock Auto
MiscObject Property moSnow Auto
MiscObject Property moTreeBark Auto
Potion Property foodSoupWater Auto

LeveledItem Property liAggregator Auto

Keyword Property kwLocTypeCity Auto
Keyword Property kwLocTypeCave Auto
Keyword Property kwLocTypeDwarvenRuin Auto
FormList Property flForageLocsHolds Auto

Spell Property spellHircinesVigil Auto
MiscObject Property moHeartwood Auto

Message Property MsgErrorCantInCombat Auto
Message Property MsgMustBeOutdoors Auto
Message Property MsgErrorCantForageHere Auto
Message Property MsgForageFailed Auto
Message Property MsgBoxForageChoice Auto
Message Property MsgBoxForageLevelUp Auto

FormList Property flScavengeMessages Auto
FormList Property flScavengeArchetypes Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)

	DebugMode("_DS_HB_mgef_ForageInterior OnEffectStart")
	
	If (dsGlobals.gPreventInCombat && PlayerRef.IsInCombat())
		DebugMode("Failed: IsInCombat")
		MsgErrorCantInCombat.Show()
		Return
	EndIf

	int region = GetForageRegion()
	If (region < 0)
		DebugMode("Failed: invalid region")
		MsgMustBeOutdoors.Show()
		Return
	EndIf

	int foragelevel = dsGlobals.gForageLevel
	DebugMode("foragelevel = " + foragelevel)
	
	; Selective foraging
	; 0 Anything
	; 1 Firewood
	; 2 Edibles
	; 3 Bones
	; 4 Ingredients
	; 5 Cancel
	;
	int actionToTake = 0
	If (foragelevel > 0)
		int button = MsgBoxForageChoice.Show()
		If (button == 5)
			Return
		EndIf
		actionToTake = button
	EndIf

	DebugMode("actionToTake = " + actionToTake)
	
	bool isCave = (region == 10)
	bool isDwemer = (region == 11)

	LeveledItem forageitems
	LeveledItem forageitems_superior
	If (actionToTake == 0)
		If isCave
			forageitems = liForageAnything_Cave
			forageitems_superior = forageitems
		ElseIf isDwemer
			forageitems = liForageAnything_Dwemer
			forageitems_superior = forageitems
		Else
			forageitems = flForageAnything.GetAt(region) as LeveledItem
			forageitems_superior = forageitems
		EndIf
	ElseIf (actionToTake == 1)
		If isCave
			forageitems = liForageFirewood_Cave
		ElseIf isDwemer
			forageitems = liForageFirewood_Dwemer
		Else
			forageitems = liForageFirewood
		EndIf
		forageitems_superior = forageitems
	ElseIf (actionToTake == 2)
		If isCave
			forageitems = liForageEdibles_Cave
			forageitems_superior = liForageEdibles_Cave_Superior
		ElseIf isDwemer
			forageitems = liForageEdibles_Dwemer
			forageitems_superior = liForageEdibles_Dwemer_Superior
		Else
			forageitems = liForageEdibles
			forageitems_superior = liForageEdibles_Superior
		EndIf
	ElseIf (actionToTake == 3)
		If isCave
			forageitems = liForageBones_Cave
			forageitems_superior = liForageBones_Cave_Superior
		ElseIf isDwemer
			forageitems = liForageBones_Dwemer
			forageitems_superior = liForageBones_Dwemer_Superior
		Else
			forageitems = liForageBones
			forageitems_superior = liForageBones_Superior
		EndIf
	ElseIf (actionToTake == 4)
		If isCave
			forageitems = liForageIngredients_Cave
			forageitems_superior = liForageIngredients_Cave_Superior
		ElseIf isDwemer
			forageitems = liForageIngredients_Dwemer
			forageitems_superior = liForageIngredients_Dwemer_Superior
		Else
			forageitems = flForageIngredients.GetAt(region) as LeveledItem
			forageitems_superior = flForageIngredients_Superior.GetAt(region) as LeveledItem
		EndIf
	EndIf
	DebugMode("forageitems = " + forageitems + " ; forageitems_superior = " + forageitems_superior)
	
	; Determine the foraging bonus / penalty
	;
	int bonus = (foragelevel * 5)
	bool hasforager = PlayerRef.HasMagicEffect(mgefForager)
	bool haspet_rabbit = dsPlayer.HasPetHare()
	bool haspet_fox = dsPlayer.HasPetFox()
	DebugMode("hasforager = " + hasforager + " ; haspet_rabbit = " + haspet_rabbit + " ; haspet_fox = " + haspet_fox)
	
	If hasforager
		bonus += 5
	EndIf
	If haspet_rabbit
		bonus += 10
	EndIf
	If haspet_fox
		bonus += 10
	EndIf
	bool getwood = PlayerRef.HasSpell(spellHircinesVigil) && bonus >= 55 && Utility.RandomInt() >= 85

	If isCave
		bonus += ForageRollModifier_Cave
	ElseIf isDwemer
		bonus += ForageRollModifier_Dwemer
	ElseIf ForageRollModifiers && region < ForageRollModifiers.Length
		bonus += ForageRollModifiers[region]
	EndIf
	
	; Foraging for Firewood is trivial
	If actionToTake == 1
		bonus += 50
	EndIf
	
	; Superior foraging results if there's enough accumulated bonus
	;
	If bonus >= 70
		DebugMode("Player qualifies for superior results.")
		forageitems = forageitems_superior
	EndIf
	
	; Make a roll...
	;
	int baseroll = Utility.RandomInt()
	int totalroll = baseroll + bonus
	DebugMode("baseroll = " + baseroll + " ; bonus = " + bonus)
	
	; Experience / level up
	;
	bool levelup = False
	If (foragelevel < 10)
		int forageexp = dsGlobals.gForageExp
		forageexp += baseroll
		If ( \
			(foragelevel == 0 && forageexp > 99) || \
			(foragelevel == 1 && forageexp > 449) || \
			(foragelevel == 2 && forageexp > 899) || \
			(foragelevel == 3 && forageexp > 1199) || \
			(foragelevel == 4 && forageexp > 1499) || \
			(foragelevel == 5 && forageexp > 2024) || \
			(foragelevel == 6 && forageexp > 2774) || \
			(foragelevel == 7 && forageexp > 3749) || \
			(foragelevel == 8 && forageexp > 5149) || \
			(foragelevel == 9 && forageexp > 6199) \
		)
			levelup = True
		ElseIf (foragelevel == 10)
			forageexp = 6200
		EndIf
		dsGlobals.gForageExp = forageexp
	EndIf
	
	; Results
	;
	bool success = totalroll > 75
	
	bool rockin = (dsActions.GetHuntingKnife() < 0) && (PlayerRef.GetItemCount(moSharpRock) == 0 && Utility.RandomInt() > 55)
	
	bool treebark = !PlayerRef.IsInInterior() && actionToTake == 1 && dsGlobals.isTanningLoaded
	int bark_count = 0
	If treebark
		baseroll = Utility.RandomInt()
		If hasforager || foragelevel > 1
			baseroll += 15
		EndIf
		If region == 0 && baseroll > 25
			bark_count = 2
		ElseIf region == 1 && baseroll > 15
			bark_count = 4
		ElseIf region == 2 && baseroll > 30
			bark_count = 3
		ElseIf region == 3 && baseroll > 20
			bark_count = 3
		ElseIf region == 4 && baseroll > 35
			bark_count = 3
		ElseIf region == 5 && baseroll > 30
			bark_count = 1
		ElseIf region == 6 && baseroll > 15
			bark_count = 4
		ElseIf region == 7 && baseroll > 25
			bark_count = 2
		ElseIf region == 8 && baseroll > 30
			bark_count = 2
		ElseIf region == 9 && baseroll > 25
			bark_count = 2
		Else
			treebark = False
		EndIf
		If baseroll > 80
			bark_count += 1
		EndIf
	EndIf
	
	; This is a bypass. It's for those not running a needs mod, just making soup for fun.
	bool soupwater = actionToTake == 2 && dsGlobals.gEnableSoupsStews && !dsGlobals.isINEEDLoaded
	int water_count = 3
	
	bool snow = !PlayerRef.IsInInterior() && actionToTake == 2 && dsGlobals.isRNDLoaded
	int snow_count = 0
	If snow
		If (region == 0 && Utility.RandomInt() > 65)
			snow_count = 1
		ElseIf (region == 1 && Utility.RandomInt() > 80)
			snow_count = 1
		ElseIf (region == 2 && Utility.RandomInt() > 25)
			snow_count = 2
		ElseIf (region == 3 && Utility.RandomInt() > 25)
			snow_count = 2
		ElseIf (region == 4 && Utility.RandomInt() > 10)
			snow_count = 3
		ElseIf (region == 5 && Utility.RandomInt() > 65)
			snow_count = 1
		ElseIf (region == 6 && Utility.RandomInt() > 80)
			snow_count = 1
		ElseIf (region == 7 && Utility.RandomInt() > 80)
			snow_count = 1
		ElseIf (region == 8 && Utility.RandomInt() > 5)
			snow_count = 3
		Else
			snow = False
		EndIf
	EndIf
	
	liAggregator.Revert()
	
	; Scavenging system
	bool scavenged = foragelevel < 7 && Utility.RandomInt() > 85 || foragelevel > 6 && Utility.RandomInt() > 75
	DebugMode("Scavenged something = " + scavenged)
	Message scavengemessage
	Form scavengeitem
	If scavenged
		int i = flScavengeMessages.GetSize() - 1
		int scenario = Utility.RandomInt(0, i)
		; Scenario 0 is "buried under a foot of snow". Swap it to "under a cover of leaves" for non-snowy regions.
		If scenario == 0 && region != 4 && region != 8
			scenario = 1
		; Scenario 9 is "inside a crate overgrown with moss". Swap to snow for snowy regions.
		ElseIf scenario == 9 && (region == 4 || region == 8)
			scenario = 0
		EndIf
		scavengemessage = flScavengeMessages.GetAt(scenario) as Message
		i = flScavengeArchetypes.GetSize() - 1
		int archetype = Utility.RandomInt(0, i)
		scavengeitem = flScavengeArchetypes.GetAt(archetype)
		liAggregator.AddForm(scavengeitem, 1, 1)
		DebugMode("Scavenge scenario = " + scenario + " ; archetype = " + archetype)
	EndIf
	
	; Tracks
	Actor tracked = none
	string tracked_name
	string tracked_dir
	If !scavenged
		int trackroll = Utility.RandomInt()
		If PlayerRef.HasMagicEffect(mgefTracker)
			trackroll += 15
		EndIf
		If foragelevel > 9
			trackroll += 80
		ElseIf foragelevel > 7
			trackroll += 65
		ElseIf foragelevel > 5
			trackroll += 50
		ElseIf foragelevel > 3
			trackroll += 40
		ElseIf foragelevel > 1
			trackroll += 30
		EndIf
		If trackroll > 99
			DebugMode("Attempting tracking...")
			dsTracksFinder.Start()
			tracked = dsTracksFinder.AnimalFound.GetActorRef()
			DebugMode("found = " + tracked)
			dsTracksFinder.Stop()
			dsTracksFinder.Reset()
		EndIf
	EndIf

	If dsGlobals.gForageTimed
		dsActions.FadeToBlack()
		dsActions.AdvanceGameTime(1.0)
		dsActions.FadeFromBlack()
	EndIf
	
	If levelup
		MsgBoxForageLevelUp.Show()
		dsGlobals.gForageLevel = foragelevel + 1
	EndIf
	
	If success
		int extras = 1
		If (haspet_rabbit || haspet_fox)
			extras += 1
		EndIf
		If (actionToTake == 1)
			extras += foragelevel
		ElseIf (foragelevel > 8 && Utility.RandomInt() > 25)
			extras += 1
		ElseIf (foragelevel > 6 && foragelevel < 9 && Utility.RandomInt() > 50)
			extras += 1
		ElseIf (foragelevel > 4 && foragelevel < 7 && Utility.RandomInt() > 75)
			extras += 1
		EndIf
		DebugMode("extras = " + extras)
		While (extras)
			extras -= 1
			DebugMode("Giving player " + forageitems)
			liAggregator.AddForm(forageitems, 1, 1)
		EndWhile
	EndIf
	
	If rockin
		DebugMode("Giving player sharp rock.")
		liAggregator.AddForm(moSharpRock, 1, 1)
	EndIf
	
	If snow
		DebugMode("Giving player snow x " + snow_count)
		liAggregator.AddForm(moSnow, 1, snow_count)
	EndIf
	
	If getwood
		DebugMode("Giving player heartwood.")
		liAggregator.AddForm(moHeartwood, 1, 1)
	EndIf
	
	If treebark
		DebugMode("Give player tree bark x " + bark_count)
		liAggregator.AddForm(moTreeBark, 1, bark_count)
	EndIf
	
	If soupwater
		DebugMode("Give player soup water.")
		liAggregator.AddForm(foodSoupWater, 1, water_count)
	EndIf

	If scavenged
		scavengemessage.Show()
		PlayerRef.AddItem(liAggregator)
	ElseIf success || rockin || snow || getwood || soupwater
		PlayerRef.AddItem(liAggregator)
	ElseIf tracked == None
		MsgForageFailed.Show()
	EndIf
	
	If tracked != None
		DebugMode("Tracking debug:")
		DebugMode("MyX = " + PlayerRef.X + " MyY = " + PlayerRef.Y + " MyZ = " + PlayerRef.Z)
		DebugMode("FoundX = " + tracked.X + " FoundY = " + tracked.Y + " FoundZ = " + tracked.Z)
		tracked_name = dsAnimals.GetRaceName(tracked.GetRace())
		DebugMode("Race = " + tracked.GetRace() + " '" + tracked_name + "'")
		tracked_dir = "somewhere"
		If foragelevel < 3
			Debug.MessageBox("Out foraging, you found some " + tracked_name + " sign. May be one nearby.")
		Else
			tracked_dir = GetDirectionTowardRef(tracked, foragelevel > 4)
			Debug.MessageBox("Out foraging, you found some " + tracked_name + " tracks, heading " + tracked_dir + ".")
		EndIf
		DebugMode("Direction = '" + tracked_dir + "'")
	EndIf

EndEvent


; Regions:
; 0 Eastmarch
; 1 Falkreath
; 2 Haafingar
; 3 Hjaalmarch
; 4 Pale
; 5 Reach
; 6 Rift
; 7 Whiterun
; 8 Winterhold
; 9 Solstheim
; 10 Cave
; 11 Dwarven Ruin

int Function GetForageRegion()
	Location loc = PlayerRef.GetCurrentLocation()
	If (PlayerRef.IsInInterior())
		If (loc && loc.HasKeyword(kwLocTypeCave))
			DebugMode("GetForageRegion = 10")
			Return 10
		EndIf
		If (loc && loc.HasKeyword(kwLocTypeDwarvenRuin))
			DebugMode("GetForageRegion = 11")
			Return 11
		EndIf
		DebugMode("GetForageRegion = -2")
		Return -2
	EndIf

	int region = -1

	; Try Location first, which is most accurate. Also prevent foraging in cities.
	region = GetRegionFromLocation()
	
	; Try WorldSpace regions (including weather), generally accurate.
	If (region == -1)
		region = GetRegionFromWorld()
	EndIf
	
	; Last resort, try to use nearby flora / trees as clues.
	If (region == -1)
		region = GetRegionFromFlora()
	EndIf
	
	DebugMode("GetForageRegion = " + region)
	Return region
EndFunction

int Function GetRegionFromLocation()

	int i
	Location loc
	
	; Prevent foraging in cities:
	loc = PlayerRef.GetCurrentLocation()
	If (loc && loc.HasKeyword(kwLocTypeCity))
		DebugMode("GetRegionFromLocation = -2")
		Return -2
	EndIf
	
	; These are specific locations (on the map) within each Hold:
	i = flForageLocsHolds.GetSize()
	While (i)
		i -= 1
		loc = flForageLocsHolds.GetAt(i) as Location
		If (PlayerRef.IsInLocation(loc))
			DebugMode("GetRegionFromLocation = " + i)
			Return i
		EndIf
	EndWhile
	
	DebugMode("GetRegionFromLocation = -1")
	Return -1

EndFunction

int Function GetRegionFromWorld()

	dsGlobals.gRegionIndex = -1
	spelRegionDetect.Cast(PlayerRef)
	int ticks = 8
	While (dsGlobals.gRegionIndex == -1 && ticks > 0)
		Utility.Wait(0.25)
		ticks -= 1
	EndWhile
	
	DebugMode("GetRegionFromWorld = " + dsGlobals.gRegionIndex)
	Return dsGlobals.gRegionIndex
	
EndFunction

int Function GetRegionFromFlora()

	DebugMode("GetRegionFromFlora = 2")

	; Default to Haafingar... fuzzy fix for Dawnguard
	Return 2

EndFunction

string Function GetDirectionTowardRef(ObjectReference akTarget, bool abDetailed)
	float PX = PlayerRef.X
	float PY = PlayerRef.Y
	float TX = akTarget.X
	float TY = akTarget.Y
	float EastWest = TX - PX
	float NorthSouth = TY - PY
	float EWA = Math.abs(EastWest)
	float NSA = Math.abs(NorthSouth)
	float EWF = EWA / 2
	float NSF = NSA / 2
	DebugMode("EastWest = " + EastWest + " NorthSouth = " + NorthSouth)
	DebugMode("EWA = " + EWA + " NSA = " + NSA + " EWF = " + EWF + " NSF = " + NSF)
	If abDetailed
		If NorthSouth > 0 && NSF > EWA
			Return "north"
		ElseIf NorthSouth > 0 && EastWest > 0 && NSA >= EWF
			Return "northeast"
		ElseIf EastWest > 0 && EWF > NSA
			Return "east"
		ElseIf EastWest > 0 && NorthSouth <= 0 && EWA >= NSF
			Return "southeast"
		ElseIf NorthSouth <= 0 && NSF > EWA
			Return "south"
		ElseIf NorthSouth <= 0 && EastWest <= 0 && NSA >= EWF
			Return "southwest"
		ElseIf EastWest <= 0 && EWF > NSA
			Return "west"
		ElseIf EastWest <= 0 && NorthSouth > 0 && EWA >= NSF
			Return "northwest"
		EndIf
	Else
		If NorthSouth > 0 && EWA <= NSA
			Return "north"
		ElseIf EastWest > 0 && EWA > NSA
			Return "east"
		ElseIf NorthSouth <= 0 && EWA <= NSA
			Return "south"
		ElseIf EastWest <= 0 && EWA > NSA
			Return "west"
		EndIf
	EndIf
	Return "in opposite directions simultaneously"
EndFunction


; -- DebugMode
;
Function DebugMode(string sMsg)
	If dsGlobals.gDebugMode
		Debug.Trace("HUNTERBORN DEBUG :: " + sMsg)
	EndIf
EndFunction

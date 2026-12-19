; ehh prob remove
nm_QuestRotate(){
	global QuestGatherField, RotateQuest, BlackQuestCheck, BlackQuestComplete, LastBlackQuest, BrownQuestCheck, BuckoQuestCheck, BuckoQuestComplete, RileyQuestCheck, RileyQuestComplete, HoneyQuestCheck, PolarQuestCheck, GatherFieldBoostedStart, LastGlitter, MondoBuffCheck, PMondoGuid, LastGuid, MondoAction, LastMondoBuff, bitmaps
    
	if BlackQuestCheck = False
    && BrownQuestCheck = False
    && BuckoQuestCheck = False
    && RileyQuestCheck = False
    && HoneyQuestCheck = False
    && PolarQuestCheck = False
		return

    local Interrupts := ["Night", "Mondo", "GatherBoost"]
    for Interrupt in Interrupts
        if nm_%Interrupt%Interrupt() = True 
            return

    ; Functions should not have to check QuestCheck, that is callers job.
    local QuestGivers := ["Polar", "Brown", "Black", "Riley", "Bucko", "Honey"]
    for Giver in QuestGiver
        if %Giver%QuestCheck = True
            nm_%Giver%Quest()
}

nm_QuestProg(QuestGiver)
{
    ; This function will return the QuestProgress of the passed givers current quest as an object.
    ; example: 
    ; {Title: "Aromatic Pie", }
}

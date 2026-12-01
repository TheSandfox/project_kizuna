library Tip requires ToastPopup

	struct Tip

		static trigger TRIGGER = CreateTrigger()
		static integer TIP_MAX = 0
		static real TIP_INTERVAL = 2.0

		static method act takes nothing returns nothing
			call ToastPopup.showAll("textures/help/help_00.blp",/*
			*/"중립 오브젝트를 발견하면 우클릭으로 상호작용해보세요."/*
			*/,"",gg_snd_Hint)
		endmethod

		static method init takes nothing returns nothing
			call TriggerRegisterTimerEvent(TRIGGER,TIP_INTERVAL,false)
			call TriggerAddCondition(TRIGGER,function thistype.act)
		endmethod

	endstruct

endlibrary
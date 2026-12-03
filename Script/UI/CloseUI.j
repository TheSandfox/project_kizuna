library CloseUI requires UI

	struct CloseUI extends array

		private static trigger P_ESC_TRIGGER

		delegate Array list

		method close takes integer uiId returns nothing
			call UI(uiId).close()
			// if order == ORDER_STAT_INDICATOR then
			// 	call StatIndicator.getByPlayer(Player(this)).close()
			// 	return
			// endif
			// if order == ORDER_SLOT_CHANGER then
			// 	call SlotChanger(this).close()
			// 	return
			// endif
			// if order == ORDER_POWERUP_UI then
			// 	call PowerupUI(this).close()
			// 	return
			// endif
			// if order == ORDER_TRASHCAN then
			// 	call TrashcanUI(this).close()
			// 	return
			// endif
			// if order == ORDER_WARP then
			// 	call WarpUI(this).close()
			// endif
		endmethod

		static method act takes nothing returns nothing
			local thistype this = GetPlayerId(GetTriggerPlayer())
			call close(getLastValue())
		endmethod

		static method create takes player p returns thistype
			local thistype this = GetPlayerId(p)
			call BlzTriggerRegisterPlayerKeyEvent(P_ESC_TRIGGER,p,OSKEY_ESCAPE,0,true)
			set .list = UI.getPlayerCloseableList(p)
			return this
		endmethod

		static method onInit takes nothing returns nothing
			set P_ESC_TRIGGER = CreateTrigger()
			call TriggerAddCondition(P_ESC_TRIGGER,function thistype.act)
		endmethod

	endstruct

endlibrary
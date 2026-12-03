library UIManager requires PowerupUI, Waygate, Trashcan

	struct UIManager extends array

		private static trigger P_ESC_TRIGGER

		Array closeable_list
		
		Unit target
		StatIndicator stat_indicator
		SlotChanger slot_changer
		PowerupUI powerup_ui

		timer main_timer
		
		real ability_error_lifespan 

		method operator owner takes nothing returns player
			return Player(this)
		endmethod

		method close takes integer uiId returns nothing
			call UI(uiId).close()
		endmethod

		static method act takes nothing returns nothing
			local thistype this = GetPlayerId(GetTriggerPlayer())
			call close(.closeable_list.getLastValue())
		endmethod

		method displayError takes nothing returns nothing
			if GetLocalPlayer() == Player(this) then
				call BlzFrameSetText(FRAME_ABILITY_ERROR,EVT_ERROR_MESSAGE)
				call PlaySoundBJ(gg_snd_Error)
			endif
			if EVT_ERROR_TIME <= 0. then
				set .ability_error_lifespan = 2.0
			else
				set .ability_error_lifespan = EVT_ERROR_TIME
			endif
		endmethod

		static method errorCallback takes nothing returns nothing
			local thistype this = GetPlayerId(EVT_ERROR_PLAYER)
			if this >= CONFIG_PLAYER_MAX then
				return
			endif
			call displayError()
		endmethod

		method refreshName takes nothing returns nothing
			if GetLocalPlayer() == .owner then
				// call BlzFrameSetVisible(FRAME_NAME,.target > 0)
				// call BlzFrameSetText(FRAME_NAME,.target.origin_name)
			endif
		endmethod

		method refreshAbilityIconsTarget takes nothing returns nothing
			local integer i = 0
			loop
				exitwhen i >= 10
				call AbilityIcon.getPlayerIcon(Player(this),i).setTarget(.target.getAbility(i))
				set i = i + 1
			endloop
		endmethod

		method refreshAbilityIcons takes nothing returns nothing
			local integer i = 0
			local AbilityIcon ai = 0
			loop
				exitwhen i >= 10
				set ai = AbilityIcon.getPlayerIcon(Player(this),i)
				call ai.refresh()
				if ai.mouse_in then
					call ai.refreshTooltip()
				endif
				set i = i + 1
			endloop
		endmethod

		method refreshPeriodic takes nothing returns nothing
			if GetLocalPlayer() == Player(this) then
				/*체력바*/
				call BlzFrameSetVisible(FRAME_HP_FILL,.target.maxhp > 0.)
				call BlzFrameSetPoint(FRAME_HP_FILL,FRAMEPOINT_TOPRIGHT,FRAME_HP_BAR,FRAMEPOINT_TOPLEFT,Math.px2Size(P_BAR_WIDTH)*(.target.hp/.target.maxhp),0.)
				call BlzFrameSetVisible(FRAME_MP_FILL,.target.maxmp > 0.)
				if .target.maxmp > 0. then
					call BlzFrameSetPoint(FRAME_MP_FILL,FRAMEPOINT_TOPRIGHT,FRAME_MP_BAR,FRAMEPOINT_TOPLEFT,Math.px2Size(P_BAR_WIDTH)*(.target.mp/.target.maxmp),0.)
				endif
				call BlzFrameSetText(FRAME_HP_TEXT,I2S(MathRound(.target.hp))+" / "+I2S(MathRound(.target.maxhp))+" (+"+R2SW(.target.hpregen*UDG_STAT_SCALE[ENUM_STAT_HPREGEN],1,1)+")")
				call BlzFrameSetVisible(FRAME_MP_TEXT,.target.maxmp > 0.)
				call BlzFrameSetText(FRAME_MP_TEXT,I2S(MathRound(.target.mp))+" / "+I2S(MathRound(.target.maxmp))+" (+"+R2SW(.target.mpregen*UDG_STAT_SCALE[ENUM_STAT_MPREGEN],1,1)+")")
				/*쉴드게이지*/
				call BlzFrameSetVisible(FRAME_SP_BAR,Shield(.target).count > 0)
				call BlzFrameSetVisible(FRAME_SP_FILL,Shield(.target).shield_max > 0.)
				if Shield(.target).shield_max > 0. then
					call BlzFrameSetPoint(FRAME_SP_FILL,FRAMEPOINT_TOPRIGHT,FRAME_SP_BAR,FRAMEPOINT_TOPLEFT,Math.px2Size(P_BAR_WIDTH)*(Shield(.target).shield_amount/Shield(.target).shield_max),0.)
				endif
				call BlzFrameSetVisible(FRAME_SP_TEXT,Shield(.target).count > 0)
				call BlzFrameSetText(FRAME_SP_TEXT,I2S(MathRound(Shield(.target).shield_amount))+" / "+I2S(MathRound(Shield(.target).shield_max)))
				/*레벨*/
				call BlzFrameSetText(FRAME_LEVEL_TEXT," Lv."+I2S(.target.level)+" ")
				/*경험치바&경험치텍스트*/
				call BlzFrameSetVisible(FRAME_EXP_FILL,.target.exp > 0.)
				call BlzFrameSetPoint(FRAME_EXP_FILL,FRAMEPOINT_TOPRIGHT,FRAME_EXP_BAR,FRAMEPOINT_TOPLEFT,Math.px2Size(P_BAR_WIDTH)*(.target.exp/I2R(.target.maxexp)),0.)
				call BlzFrameSetText(FRAME_EXP_TEXT,I2S(R2I(.target.exp))+" / "+I2S(.target.maxexp)+" ("+R2SW((.target.exp*100.0)/I2R(.target.maxexp),1,1)+"%)")
			endif
			/*어빌아이콘*/
			call refreshAbilityIcons()
			/*스탯아이콘*/
			if .stat_indicator.visible_flag then
				call stat_indicator.refresh()
			endif
			/*어빌리티 에러*/
			if .ability_error_lifespan > 0. then
				set .ability_error_lifespan = .ability_error_lifespan - 0.1
				if .ability_error_lifespan < 0. then
					set .ability_error_lifespan = 0.
					if GetLocalPlayer() == Player(this) then
						call BlzFrameSetText(FRAME_ABILITY_ERROR,"")
					endif
				endif
			endif
		endmethod

		method setTarget takes Unit nt returns nothing
			set .target = nt
			call BuffIndicator(this).setTarget(nt)
			call refreshAbilityIconsTarget()
			call .stat_indicator.setTarget(nt)
			call refreshName()
			call refreshPeriodic()
		endmethod

		static method timerAction takes nothing returns nothing
			local thistype this = Timer.getData(GetExpiredTimer())
			call refreshPeriodic()
		endmethod

		static method onLevel takes nothing returns nothing
			local Unit u = EVT_LEVEL_UNIT
			local thistype this = 0
			if EVT_LEVEL_UNIT <= 0 then
				return
			endif
			set this = GetPlayerId(u.owner)
			call setTarget(.target)
		endmethod

		static method create takes player p returns thistype
			local thistype this = GetPlayerId(p)
			local integer i = 0
			local AbilityIcon ia = 0
			// local StatItem sa = 0
			set .main_timer = Timer.new(this)
			/*어빌아이콘*/
			loop
				exitwhen i >= 10
				set ia = AbilityIcon.create(i,FRAME_CONTAINER,p)
				//call ia.setTarget(target.getAbility(i))
				set i = i + 1
			endloop
			/*UI들*/
			set .stat_indicator = StatIndicator.create(p)
			set .slot_changer = SlotChanger.create(p)
			set .powerup_ui = PowerupUI.create(p)
			/*외부프레임*/
			set .closeable_list = UI.getPlayerCloseableList(p)
			call BlzTriggerRegisterPlayerKeyEvent(P_ESC_TRIGGER,p,OSKEY_ESCAPE,0,true)
			call Scouter.create(p)
			call CameraSetup.create(p)
			call BuffIndicator.create(p)
			/*타겟리프레시*/
			call setTarget(User.getFocusUnit(p))
			/*타이머*/
			call Timer.start(.main_timer,0.1,true,function thistype.timerAction)
			return this
		endmethod

		method destroy takes nothing returns nothing
			local integer i = 0
			local IconFrame ii = 0
			call Timer.release(.main_timer)
			set .main_timer = null
		endmethod


		private static method refreshCond takes nothing returns nothing
			local thistype this = GetPlayerId(EVT_UI_REFRESH_PLAYER)
			local SlotChanger sc = SlotChanger.getByPlayer(EVT_UI_REFRESH_PLAYER)
			call refreshAbilityIconsTarget()
			if sc > 0 then
				call sc.stateDefault()
			endif
		endmethod

		private static method itemDestroyRespond takes nothing returns nothing
			local thistype this = 0
			if EVT_ITEM_DESTROY_ADDRESS1 != ItemAddress.UNIT then
				return
			endif
			set this = GetPlayerId(Unit(EVT_ITEM_DESTROY_ADDRESS2).owner)
		endmethod

		private static method ridingCallback takes nothing returns nothing
			local thistype this = GetPlayerId(Unit_prototype(EVT_RIDING_CASTER).owner)
			if GetLocalPlayer() == Player(this) then
				if EVT_RIDING_FLAG then
					call BlzFrameSetTexture(FRAME_UNRIDE_ICON_BACKDROP,"ReplaceableTextures\\CommandButtons\\BTNUnLoad.blp",0,true)
				else
					call BlzFrameSetTexture(FRAME_UNRIDE_ICON_BACKDROP,"ReplaceableTextures\\CommandButtonsDisabled\\DISBTNUnLoad.blp",0,true)
				endif
			endif
		endmethod

		private static method grabbingCallback takes nothing returns nothing
			local thistype this = GetPlayerId(Unit_prototype(EVT_GRABBING_CASTER).owner)
			if GetLocalPlayer() == Player(this) then
				if EVT_GRABBING_FLAG then
					if EVT_GRABBING_REFRESH_UI then
						call BlzFrameSetTexture(FRAME_UNGRAB_ICON_BACKDROP,"ReplaceableTextures\\CommandButtons\\BTNPickUpItem.blp",0,true)
					else
						call BlzFrameSetTexture(FRAME_UNGRAB_ICON_BACKDROP,"ReplaceableTextures\\CommandButtonsDisabled\\DISBTNPickUpItem.blp",0,true)
					endif
				else
					call BlzFrameSetTexture(FRAME_UNGRAB_ICON_BACKDROP,"ReplaceableTextures\\CommandButtonsDisabled\\DISBTNPickUpItem.blp",0,true)
				endif
			endif
		endmethod

		private static method onInit takes nothing returns nothing
			local trigger t = null
			set P_ESC_TRIGGER = CreateTrigger()
			call TriggerAddCondition(P_ESC_TRIGGER,function thistype.act)
			set t = CreateTrigger()
			call Event.register(t,ENUM_EVENT_ERROR)
			call TriggerAddCondition(t,function thistype.errorCallback)
			set t = CreateTrigger()
			call Event.register(t,ENUM_EVENT_ABILITY_UI_REFRESH)
			call TriggerAddCondition(t,function thistype.refreshCond)
			set t = CreateTrigger()
			call Event.register(t,ENUM_EVENT_RIDING)
			call TriggerAddCondition(t,function thistype.ridingCallback)
			set t = CreateTrigger()
			call Event.register(t,ENUM_EVENT_GRABBING)
			call TriggerAddCondition(t,function thistype.grabbingCallback)
			set t = null
		endmethod


		static method init takes nothing returns nothing
			call UI.initGlobalFrames()
			call PowerupUI.initFrames()
			call StatIndicator.initFrames()
			call SlotChanger.initFrames()
			call WarpUI.initFrames()
			call TrashcanUI.initFrames()
		endmethod

	endstruct

endlibrary
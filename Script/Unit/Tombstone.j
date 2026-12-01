library Tombstone

	struct Tombstone extends array

		static boolean GAME_OVER = false
		static constant string EFFECT_PATH1 = "Doodads\\Northrend\\Props\\NorthrendTombstone\\NorthrendTombstone2.mdl"
		static constant string EFFECT_PATH2 = "Abilities\\Spells\\Orc\\Reincarnation\\ReincarnationTarget.mdl"
		static constant real TICK = 0.1
		static constant real HEAL_PER_SEC = 0.1

		static trigger DECAY_TRIGGER = null
		static trigger REVIVE_TRIGGER = null
		static trigger DEATH_TRIGGER = null

		boolean exists
		AttatchedEffect ef
		Unit owner
		timer main_timer
		framehandle text

		method refresh takes nothing returns nothing
			local real val = 0.
			if GAME_OVER then
				set .owner.hp = 1.
				if GetLocalPlayer() == .owner.owner then
					call BlzFrameSetText(.text,"|cffff0000∞|r")
				endif
				// set .text = null
				return
			else
				call .owner.healUnit(.owner,.owner.maxhp*HEAL_PER_SEC*TICK)
				/*부활 예상시간 계산*/
				set val = (.owner.maxhp - .owner.hp) / ( (.owner.maxhp*HEAL_PER_SEC+(.owner.hpregen*UDG_STAT_SCALE[ENUM_STAT_HPREGEN]))*.owner.getCalculatedStatValue(ENUM_STAT_HEAL_AMP) )
				if GetLocalPlayer() == .owner.owner then
					call BlzFrameSetText(.text,"|cffff0000"+I2S(R2I(val)+1)+"|r")
				endif
				if not .exists then
					if GetLocalPlayer() == .owner.owner then
						call BlzFrameSetText(.text,"")
					endif
				endif
			endif
		endmethod

		static method timerAction takes nothing returns nothing
			local thistype this = Timer.getData(GetExpiredTimer())
			if this <= 0 or not .exists then
				return
			endif
			if .owner.isUnitType(UNIT_TYPE_DEAD) then
				call refresh()
			endif
		endmethod

		static method create takes Unit u returns thistype
			local thistype this = 0
			if not u.is_revive then
				return 0
			endif
			set this = u
			set .exists = true
			set .owner = u
			set .ef = AttatchedEffect.create(EFFECT_PATH1,.owner)
			set .main_timer = Timer.new(this)
			call Timer.start(.main_timer,TICK,true,function thistype.timerAction)
			set .text = BlzGetFrameByName("CPortraitReviveTimerText",0)
			// set .text = BlzCreateFrame("MyTextLarge",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],0,0)
			// call BlzFrameSetPoint(.text,FRAMEPOINT_CENTER,FRAME_PORTRAIT_BACKDROP,FRAMEPOINT_CENTER,0.,0.)
			/*부활타이머*/
			if GetLocalPlayer() == .owner.owner then
				call BlzFrameSetText(.text,"")
			endif
			/*색상설정*/
			call .owner.addColor(BlzConvertColorRGBA(0,0,0,255))
			/**/
			call refresh()
			return this
		endmethod

		method destroy takes nothing returns nothing
			local Effect eff = Effect.create(EFFECT_PATH2,.owner.x,.owner.y,0.,270.).setAnim(ANIM_TYPE_DEATH).setDuration(3.33)
			set eff.want_remove = true
			call Timer.pause(.main_timer)
			call Timer.release(.main_timer)
			/*정지명령*/
			call .owner.warp(GetRectCenterX(gg_rct_Spawn),GetRectCenterY(gg_rct_Spawn))
			call .owner.issueImmediateOrder("stop")
			/*부활타이머*/
			if GetLocalPlayer() == .owner.owner then
				call BlzFrameSetText(.text,"")
			endif
			/*색상설정*/
			call .owner.removeColor(BlzConvertColorRGBA(0,0,0,255))
			/*참조해제*/
			set .main_timer = null
			set .ef.want_remove = true
			call .ef.destroy()
			set .ef = 0
			set .exists = false
			/**/
		endmethod

		static method death takes nothing returns nothing
			if EVT_DEATH_UNIT <= 0 then
				return
			endif
			if not thistype(EVT_DEATH_UNIT).exists then
				call create(EVT_DEATH_UNIT)
			endif
		endmethod

		static method revive takes nothing returns nothing
			if EVT_REVIVE_UNIT <= 0 then
				return
			endif
			if thistype(EVT_REVIVE_UNIT).exists then
				call thistype(EVT_REVIVE_UNIT).destroy()
			endif
		endmethod

		static method decay takes nothing returns nothing
			if EVT_DECAY_UNIT <= 0 then
				return
			endif
			if thistype(EVT_DECAY_UNIT).exists then
				call thistype(EVT_DECAY_UNIT).destroy()
			endif
		endmethod

		static method onInit takes nothing returns nothing
			set DEATH_TRIGGER = CreateTrigger()
			call Event.register(DEATH_TRIGGER,ENUM_EVENT_DEATH)
			call TriggerAddCondition(DEATH_TRIGGER,function thistype.death)
			set REVIVE_TRIGGER = CreateTrigger()
			call Event.register(REVIVE_TRIGGER,ENUM_EVENT_REVIVE)
			call TriggerAddCondition(REVIVE_TRIGGER,function thistype.revive)
			set DECAY_TRIGGER = CreateTrigger()
			call Event.register(DECAY_TRIGGER,ENUM_EVENT_DECAY)
			call TriggerAddCondition(DECAY_TRIGGER,function thistype.decay)
		endmethod

	endstruct

endlibrary
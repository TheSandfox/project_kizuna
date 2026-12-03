library Waygate requires User, PossessiveUI

	globals
		private real P_CHANNELING_TIME = 1.5 /*워프 정신집중시간*/
		private integer P_UNIT_ID = 'ns00'
		private integer P_MINIMAP_SIZE = 512
		private framehandle P_WIDGET_CONTAINER = null
	endglobals

struct WarpWarp extends UnitActor

		static constant string EFFECT_PATH1 = "Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTo.mdl"
		static constant string EFFECT_PATH2 = "Abilities\\Spells\\Human\\MassTeleport\\MassTeleportTarget.mdl"

		Effect ef = 0
		boolean move = false

		method onComplete takes nothing returns nothing
			call .caster.warp(.x,.y)
			/*set .caster.x = .x
			set .caster.y = .y*/
			call Effect.create(EFFECT_PATH2,.caster.x,.caster.y,0.,270.).setDuration(2.)
			call .caster.issueImmediateOrder("stop")
			/*카메라이동*/
			if .move then
				if GetLocalPlayer() == .caster.owner then
					call PanCameraToTimed(.caster.x,.caster.y,0.)
				endif	
			endif
			/*핑*/
			if GetLocalPlayer() == .caster.owner then
				call PingMinimapEx(.caster.x,.caster.y,1.5,0,128,255,false)
			endif
		endmethod

		static method create takes Unit caster, real x, real y, boolean move returns thistype
			local thistype this = allocate(caster,0,x,y,0,P_CHANNELING_TIME,true)
			set .move = move
			set .suspend_rclick = true
			set .suspend_stop = true
			set .ef = Effect.create(EFFECT_PATH1,.caster.x,.caster.y,.0,270.)
			set .progress_bar = ProgressBar.create("차원문 이동",.caster.owner)
			call User.addInputLayer(caster.owner,CONFIG_INPUT_LAYER_EXTRA_BEHAVIOR)
			return this
		endmethod

		method onDestroy takes nothing returns nothing
			call .ef.kill()
			call User.removeInputLayer(caster.owner,CONFIG_INPUT_LAYER_EXTRA_BEHAVIOR)
		endmethod

	endstruct

	struct WarpDestination extends array

		static integer S_COUNTER = 0
		static integer S_ICON_SIZE = 40
		
		framehandle btn /*버튼프레임*/
		real x /*목적지좌표*/
		real y /*목적지좌표*/
		trigger press_trigger

		static method pressCallback takes nothing returns nothing
			local thistype this = Trigger.getData(GetTriggeringTrigger())
			local PossessiveUI ui = PossessiveUI(UI.getByPlayerRaw(GetTriggerPlayer(),ENUM_UI_WARP_UI))
			local UIPossess actor = 0
			local Unit caster
			if ui <= 0 then
				return
			endif
			set actor = ui.getPossessActor()
			if actor > 0 then
				set caster = actor.caster
				call actor.destroy()
				call WarpWarp.create(caster,.x,.y,true)
			endif
		endmethod

		method initFrames takes nothing returns nothing
			local framehandle f = null
			local real newX = (R2I(((.x - CONFIG_MIN_X) / (CONFIG_MAX_X - CONFIG_MIN_X))*5)+0.5)/5.0
			local real newY = (R2I(((.y - CONFIG_MIN_Y) / (CONFIG_MAX_Y - CONFIG_MIN_Y))*5)+0.5)/5.0
			/**/
			set .btn = BlzCreateSimpleFrame("CWarpUIWidget",P_WIDGET_CONTAINER,this)
			call BlzFrameSetPointPixel(.btn,FRAMEPOINT_TOPLEFT,FRAME_WARP_UI_MINIMAP,FRAMEPOINT_BOTTOMLEFT,/*
				*/(-S_ICON_SIZE/2)+P_MINIMAP_SIZE*newX,/*
				*/(-S_ICON_SIZE/2)+S_ICON_SIZE+P_MINIMAP_SIZE*newY/*
			*/)
			call BlzFrameSetPointPixel(.btn,FRAMEPOINT_BOTTOMRIGHT,FRAME_WARP_UI_MINIMAP,FRAMEPOINT_BOTTOMLEFT,/*
				*/(-S_ICON_SIZE/2)+S_ICON_SIZE+P_MINIMAP_SIZE*newX,/*
				*/(-S_ICON_SIZE/2)+P_MINIMAP_SIZE*newY/*
			*/)
			/**/
			call BlzTriggerRegisterFrameEvent(.press_trigger,.btn,FRAMEEVENT_CONTROL_CLICK)
			call TriggerAddCondition(.press_trigger,function thistype.pressCallback)
			/**/
			set f = null
		endmethod

		static method create takes real x, real y returns thistype
			local thistype this = S_COUNTER
			set .x = x
			set .y = y
			set .press_trigger = Trigger.new(this)
			call initFrames()
			set S_COUNTER = S_COUNTER + 1
			return this
		endmethod

		method destroy takes nothing returns nothing
			call BlzDestroyFrame(.btn)
			set .btn = null
			call Trigger.remove(.press_trigger)
			set .press_trigger = null
		endmethod

	endstruct

	struct WarpUI extends PossessiveUI

		private static boolean S_INIT_FRAME = false
		private static framehandle S_BTN_CLOSE = null
		
		stub method openFilter takes Unit caster returns boolean
			return caster.is_revive
		endmethod

		stub method onVisible takes boolean flag returns nothing
			call super.onVisible(flag)
			if GetLocalPlayer() == .owner then
				call PlaySoundBJ(gg_snd_BigButtonClick)
			endif
		endmethod

		static method buttonCallback takes nothing returns nothing
			local thistype this = getByPlayer(GetTriggerPlayer())
			if this <= 0 then
				return
			endif
			call close()
		endmethod

		static method initFrames takes nothing returns nothing
			local trigger t = CreateTrigger()
			/*닫기버튼*/
			set S_BTN_CLOSE = BlzGetFrameByName("CWarpUICloseButton",0)
			call BlzTriggerRegisterFrameEvent(t,S_BTN_CLOSE,FRAMEEVENT_CONTROL_CLICK)
			call TriggerAddCondition(t,function thistype.buttonCallback)
			/*위젯컨테이너 배치*/
			set P_WIDGET_CONTAINER = BlzGetFrameByName("CWarpUIWidgetContainer",0)
			call BlzFrameSetPoint(P_WIDGET_CONTAINER,FRAMEPOINT_TOPLEFT,FRAME_WARP_UI_MINIMAP,FRAMEPOINT_TOPLEFT,0.0,0.0)
			call BlzFrameSetPoint(P_WIDGET_CONTAINER,FRAMEPOINT_BOTTOMRIGHT,FRAME_WARP_UI_MINIMAP,FRAMEPOINT_BOTTOMRIGHT,0.0,0.0)
			/*미니맵 사이즈 조정*/
			call BlzFrameSetPointPixel(FRAME_WARP_UI_MINIMAP,FRAMEPOINT_TOPLEFT,FRAME_WARP_UI,FRAMEPOINT_CENTER,-P_MINIMAP_SIZE/2,P_MINIMAP_SIZE/2)
			call BlzFrameSetPointPixel(FRAME_WARP_UI_MINIMAP,FRAMEPOINT_BOTTOMRIGHT,FRAME_WARP_UI,FRAMEPOINT_CENTER,P_MINIMAP_SIZE/2,-P_MINIMAP_SIZE/2)
			/**/
			set t = null
		endmethod

		static method create takes player p returns thistype
			local thistype this = allocate(p,FRAME_WARP_UI,ENUM_UI_WARP_UI,CONFIG_INPUT_LAYER_WARP_UI)
			if not S_INIT_FRAME then
				call initFrames()
				set S_INIT_FRAME = true
			endif
			return this
		endmethod

		static method getByPlayer takes player p returns thistype
			return getByPlayerRaw(p,ENUM_UI_WARP_UI)
		endmethod

	endstruct

	struct Waygate extends NPC

		method onInteract takes Unit caster returns nothing
			call WarpUI.getByPlayer(caster.owner).openRequest(caster)
		endmethod

		static method create takes real x, real y returns thistype
			local thistype this = allocate(P_UNIT_ID,x,y,1.25)
			// set .level = 10
			call setAnim("Stand Alternate")
			return this
		endmethod

		static method init takes nothing returns nothing

		endmethod

	endstruct

endlibrary
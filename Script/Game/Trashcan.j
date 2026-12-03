library Trashcan requires UI, Ability

  globals 
    private integer P_UNIT_ID = 'ns01' /*쓰레기통 ID*/
    private trigger P_END_FREEZE_CALLBACK = null
		private player P_END_FREEZE_CALLBACK_PLAYER = null
    private integer array P_FREEZE_ACTOR
    private real P_CHANNELING_TIME = 3.5 /*능력버리기 정신집중시간*/

    private framehandle P_BTN_CONFIRM = null /*컨펌버튼*/
    private framehandle P_BTN_CLOSE = null /*닫기버튼*/
    private framehandle array P_BTNS /* 어빌리티버튼들 */
    private framehandle array P_CHECK /* 체크텍스쳐들 */

    private integer P_BUTTON_GAP = 4
		private integer P_BUTTON_SIZE = 64
		private integer P_BUTTON_OFFSET_Y = 88//하단에서부터

    /*버리기 fx*/
    private constant string P_FX_PATH1 = "war3.w3mod:Abilities/Spells/Items/AIil/AIilTarget.mdl"
    private constant string P_FX_PATH2 = "war3.w3mod:Abilities/Spells/Human/DispelMagic/DispelMagicTarget.mdl"
  endglobals

  struct TrashcanActor extends UnitActor

    
		// Effect ef = 0
		// boolean move = false
    Array trash_slots = 0

		method onComplete takes nothing returns nothing
      local integer i = 0
      /*어빌리티삭제*/
      loop
        exitwhen i >= .trash_slots.size
        call Ability.killUnitAbility(.caster,.trash_slots.getValue(i))
        set i = i + 1
      endloop
      call Effect.create(P_FX_PATH1,.caster.x,.caster.y,.caster.z,270.0).setDuration(2.0)
      call Effect.create(P_FX_PATH2,.caster.x,.caster.y,.caster.z,270.0).setDuration(2.0)
		endmethod

		static method create takes Unit caster, Array trashSlots returns thistype
			local thistype this = allocate(caster,0,0,0,0,P_CHANNELING_TIME,true)
			set .suspend_rclick = true
			set .suspend_stop = true
      set .trash_slots = trashSlots
			// set .ef = Effect.create(EFFECT_PATH1,.caster.x,.caster.y,.0,270.)
			set .progress_bar = ProgressBar.create("진짜로 버리는 중",.caster.owner)
			call User.addInputLayer(caster.owner,CONFIG_INPUT_LAYER_EXTRA_BEHAVIOR)
			return this
		endmethod

		method onDestroy takes nothing returns nothing
			call .trash_slots.destroy()
			call User.removeInputLayer(caster.owner,CONFIG_INPUT_LAYER_EXTRA_BEHAVIOR)
		endmethod

	endstruct

  struct TrashcanFreeze extends UnitActor

		static method create takes Unit caster returns thistype
			local thistype this = allocate(caster,0,0.,0.,0,-1,true)
			return this
		endmethod

		method onDestroy takes nothing returns nothing
			set P_END_FREEZE_CALLBACK_PLAYER = .caster.owner
			call .caster.issueImmediateOrder("stop")
			call TriggerEvaluate(P_END_FREEZE_CALLBACK)
		endmethod

	endstruct

  struct TrashcanUI extends array

    private static boolean S_ACTIVATED = false
    private static boolean array S_CHECKED

    boolean visible_flag

    method operator owner takes nothing returns player
      return Player(this)
    endmethod

    method operator freeze_actor takes nothing returns UnitActor
			return UnitActor(P_FREEZE_ACTOR[this])
		endmethod

		method operator freeze_actor= takes UnitActor act returns nothing
			set P_FREEZE_ACTOR[this] = act
		endmethod

    method getCheck takes integer slot returns boolean
      return S_CHECKED[(this*CONFIG_ABILITY_SIZE)+slot]
    endmethod

    /*체크상태 변경, UI리프레시 요청 등*/
    method refresh takes nothing returns nothing
      local integer i = 0
      local Ability targetAbility = 0
      local Unit focusUnit = User.getFocusUnit(.owner)
      local framehandle f = null
      loop
        exitwhen i >= CONFIG_ABILITY_SIZE
        /*어빌리티정보 가져오기*/
        if focusUnit > 0 then
          set targetAbility = Ability(focusUnit.getAbility(i))
        endif
        /*어빌리티 아이콘 가져오기*/
        set f = BlzGetFrameByName("CTrashcanButtonIcon",i)
        if targetAbility > 0 and focusUnit > 0 then
          /* 어빌리티 있음 */
          if GetLocalPlayer() == .owner then
            call BlzFrameSetEnable(P_BTNS[i],true)
            call BlzFrameSetTexture(f,Ability.getTypeIconPath(targetAbility.id),0,true)
          endif
        else
          /* 어빌리티 없음 */
          if GetLocalPlayer() == .owner then
            call BlzFrameSetEnable(P_BTNS[i],false)
            call BlzFrameSetTexture(f,"icons/btnblackicon.blp",0,true)
          endif
        endif
        /*체크상태에 따라 분기*/
        if getCheck(i) then
          if GetLocalPlayer() == .owner then
            call BlzFrameSetVertexColor(P_CHECK[i],BlzConvertColor(255,255,255,255))
          endif
        else
          if GetLocalPlayer() == .owner then
            call BlzFrameSetVertexColor(P_CHECK[i],BlzConvertColor(0,0,0,0))
          endif
        endif
        set i = i + 1
      endloop
      /**/
      set f = null
    endmethod

    method clearCheck takes nothing returns nothing
      local integer i = 0
      loop
        exitwhen i >= CONFIG_ABILITY_SIZE
        set S_CHECKED[(this*CONFIG_ABILITY_SIZE)+i] = false
        set i = i + 1
      endloop
      call refresh()
    endmethod

    method visibleForPlayer takes boolean flag returns nothing
			if .visible_flag != flag then
				if flag then
					if User.getCurrentInputLayer(.owner) <= CONFIG_INPUT_LAYER_TRASHCAN then
            /*체크상태 초기화*/
            call clearCheck()
						/*열림*/
						if User.getFocusUnit(.owner) > 0 then
							call Ability.cancleUnitAbilityAll(User.getFocusUnit(.owner))
						endif
						/*CLOSEUI*/
						// call CloseUI(this).add(CloseUI.ORDER_TRASHCAN)
						call User.addInputLayer(.owner,CONFIG_INPUT_LAYER_TRASHCAN)
					else
						return
					endif
				else
					/*닫힘*/
					/*CLOSEUI*/
					// call CloseUI(this).eraseFor(CloseUI.ORDER_TRASHCAN)
					call User.removeInputLayer(.owner,CONFIG_INPUT_LAYER_TRASHCAN)
          if .freeze_actor > 0 then
            call DisableTrigger(P_END_FREEZE_CALLBACK)
            call .freeze_actor.destroy()
            set .freeze_actor = 0
            call EnableTrigger(P_END_FREEZE_CALLBACK)
          endif
				endif
				// call User.enableAbilityHotkey(.owner,not flag)
			endif
			if GetLocalPlayer() == Player(this) then
				call BlzFrameSetVisible(FRAME_TRASHCAN,flag)
				call PlaySoundBJ(gg_snd_BigButtonClick)
			endif
			set .visible_flag = flag
		endmethod

    method open takes Unit caster returns nothing
			/*이미 차원문을 연 유닛이 있으면 중단(플레이어별)*/
			if .freeze_actor > 0 then
				return
			endif
			/*부활 가능한 유닛만 열 수 있음*/
			if not caster.is_revive then
				return
			endif
			call visibleForPlayer(true)
			set .freeze_actor = TrashcanFreeze.create(caster)
		endmethod

    method close takes nothing returns boolean
			if .visible_flag then
				call visibleForPlayer(false)
				return true
			else
				return false
			endif
		endmethod

    method check takes integer slot, boolean flag returns nothing
      set S_CHECKED[(this*CONFIG_ABILITY_SIZE)+slot] = flag
      call refresh()
    endmethod

    method widgetPress takes integer slot returns nothing
      call check(slot,not getCheck(slot))
    endmethod

    method buttonClose takes nothing returns nothing
      if .freeze_actor > 0 then
          call .freeze_actor.destroy()
          set .freeze_actor = 0
        else
          call visibleForPlayer(false)
        endif
    endmethod

    method buttonConfirm takes nothing returns nothing
      local Unit caster = 0
      local Array newArr
      local integer i = 0
			if .freeze_actor > 0 then
        set newArr = Array.create()
        loop
          exitwhen i >= CONFIG_ABILITY_SIZE
          if getCheck(i) then
            /*어빌리티인스턴스id가 아닌 슬롯인덱스자체를 넘긴다*/
            call newArr.add(i)
          endif
          set i = i + 1
        endloop
        if newArr.size <= 0 then
          /*체크한 항목이 아무것도 없음*/
          call newArr.destroy()
          return
        else
          set caster = freeze_actor.caster
          call freeze_actor.destroy()
          call TrashcanActor.create(caster,newArr)
        endif
			endif
    endmethod

    /* 버튼클릭시콜백 */
    static method buttonCallback takes nothing returns nothing
      local thistype this = GetPlayerId(GetTriggerPlayer())
      local integer i = 0
      if BlzGetTriggerFrame() == P_BTN_CONFIRM then
        /* 컨펌 */
        call buttonConfirm()
      elseif BlzGetTriggerFrame() == P_BTN_CLOSE then
        /* 취소 */
        call buttonClose()
      else
        /* 그외어빌리티버튼 */
        loop
          exitwhen i >= CONFIG_ABILITY_SIZE
          /* TODO ABILITY BTN */
          if BlzGetTriggerFrame() == P_BTNS[i] then
            call widgetPress(i)
            return
          endif
          set i = i + 1
        endloop
      endif
    endmethod

    static method initFrames takes nothing returns nothing
      local integer i = 0
      local integer buttonsTotalWidth = P_BUTTON_SIZE * 10 + P_BUTTON_GAP * 9
			local integer buttonX = 0
			local integer buttonY = 0
      local framehandle f = null
      local trigger t = CreateTrigger()
      /*버튼들*/
      loop
        exitwhen i >= CONFIG_ABILITY_SIZE
        /*버튼프레임*/
				set f = BlzCreateSimpleFrame("CTrashcanButton",FRAME_TRASHCAN,i)
				set buttonX = (-buttonsTotalWidth/2) + (P_BUTTON_SIZE*i) + (P_BUTTON_GAP*i)
				set buttonY = P_BUTTON_OFFSET_Y
				call BlzFrameSetPointPixel(f,FRAMEPOINT_TOPLEFT,FRAME_TRASHCAN,FRAMEPOINT_BOTTOM,buttonX,buttonY+P_BUTTON_SIZE)
				call BlzFrameSetPointPixel(f,FRAMEPOINT_BOTTOMRIGHT,FRAME_TRASHCAN,FRAMEPOINT_BOTTOM,buttonX+P_BUTTON_SIZE,buttonY)
				call BlzTriggerRegisterFrameEvent(t,f,FRAMEEVENT_CONTROL_CLICK)
        /*전역배열에 할당 - 버튼*/
				set P_BTNS[i] = f
        /*체크텍스쳐 초기화*/
        set f = BlzGetFrameByName("CTrashcanButtonCheckTexture",i)
        call BlzFrameSetVertexColor(f,BlzConvertColor(0,0,0,0))
        /*전역배열에 할당 - 체크텍스쳐*/
        set P_CHECK[i] = f
        /**/
        set i = i + 1
      endloop
      /*확인버튼*/
      set P_BTN_CONFIRM = BlzGetFrameByName("CTrashcanConfirmButton",0)
			call BlzTriggerRegisterFrameEvent(t,P_BTN_CONFIRM,FRAMEEVENT_CONTROL_CLICK)
      /*닫기버튼*/
			set P_BTN_CLOSE = BlzGetFrameByName("CTrashcanCloseButton",0)
			call BlzTriggerRegisterFrameEvent(t,P_BTN_CLOSE,FRAMEEVENT_CONTROL_CLICK)
      /*콜백*/
      call TriggerAddCondition(t,function thistype.buttonCallback)
      /**/
      set t = null
    endmethod

    /*상위 UI 활성화 시 닫힘*/
		static method inputLayerChangeCallback takes nothing returns nothing
			local thistype this = GetPlayerId(EVT_INPUT_LAYER_CHANGE_PLAYER)
			if this >= CONFIG_PLAYER_MAX then
				return
			endif
			if EVT_INPUT_LAYER_CHANGE_LAYER > CONFIG_INPUT_LAYER_TRASHCAN and /*
			*/.visible_flag then
				call DisableTrigger(GetTriggeringTrigger())
				call visibleForPlayer(false)
				call EnableTrigger(GetTriggeringTrigger())
			endif
		endmethod

    static method create takes player p returns thistype
			local thistype this = GetPlayerId(p)
			local integer i = 0
			set .visible_flag = false
      set .freeze_actor = 0
      /*체크상태초기화*/
			loop
				exitwhen i >= 10
				call check(i,false)
				set i = i + 1
			endloop
			/*프레임초기화*/
			if not S_ACTIVATED then
				call initFrames()
				set S_ACTIVATED = true
			endif
      /**/
      call refresh()
			/**/
			return this
		endmethod

    static method endFreezeCallback takes nothing returns nothing
			local thistype this = GetPlayerId(P_END_FREEZE_CALLBACK_PLAYER)
			if not IsTriggerEnabled(P_END_FREEZE_CALLBACK) then
				return
			endif
			set .freeze_actor = 0
			call visibleForPlayer(false)
		endmethod

    static method onInit takes nothing returns nothing
			local trigger t = CreateTrigger()
			/*인풋레이어 변경 시(파워업창 열리면 슬롯체인져를 닫아야함*/
			set t = CreateTrigger()
			call Event.register(t,ENUM_EVENT_INPUT_LAYER_CHANGE)
			call TriggerAddCondition(t,function thistype.inputLayerChangeCallback)
      /*얼리기 행위자 소멸 시*/
			set P_END_FREEZE_CALLBACK = CreateTrigger()
			call TriggerAddCondition(P_END_FREEZE_CALLBACK,function thistype.endFreezeCallback)
			/**/
			set t = null
		endmethod

  endstruct

  struct Trashcan extends NPC

		method onInteract takes Unit caster returns nothing
			if User.getCurrentInputLayer(caster.owner) <= CONFIG_INPUT_LAYER_TRASHCAN then
				call TrashcanUI(GetPlayerId(caster.owner)).open(caster)
			endif
		endmethod

		static method create takes real x, real y returns thistype
			local thistype this = allocate(P_UNIT_ID,x,y,1.25)
			return this
		endmethod

		static method init takes nothing returns nothing
      call create(GetRectCenterX(gg_rct_Trashcan),GetRectCenterY(gg_rct_Trashcan))
		endmethod

	endstruct

endlibrary
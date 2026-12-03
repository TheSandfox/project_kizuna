/**
C버튼 누르면 나오는 그거(스탯창)
*/
library StatIndicator requires UI

	globals

		private framehandle P_BTN_MENU = null
		private framehandle P_BTN_CLOSE = null

		private framehandle array P_STAT_ITEM[32]
		private framehandle array P_STAT_ICON[32]
		private framehandle array P_STAT_NAME[32]
		private framehandle array P_STAT_VALUE[32]

		private constant integer P_STAT_ITEM_OFFSET_Y = 64/* 박스최상단에서부터 */
		private constant integer P_STAT_ITEM_HEIGHT = 24 /* 아이템 한개 높이 */
		private constant integer P_STAT_ITEM_INSET_HORIZONTAL = 24 /* 인디케이터 전체 박스 기준 좌우 인셋 */
		private constant integer P_STAT_ITEM_GAP = 8 /* 아이템들 간 상하간격 */

		private constant integer array P_STAT_MAPPING
		private integer P_STAT_COUNTS = 0

	endglobals

	struct StatItem extends array
	
		player owner
		integer stat_index
		integer index
		integer format		/*0 int, 1 real, 2 percent*/
		Unit target
	
		private static framehandle P_BUTTON_CLOSE = null
	
		method refresh takes nothing returns nothing
			local real r = 0.
			// local real r2 = 0.
			local string color = ""
			// local string tooltip = ""
			// // call BJDebugMsg("옹")
			set r = .target.getCalculatedStatValue(.stat_index) - .target.getPureStatValue(.stat_index)
			if r <= -0.01 then
				/*음수*/
				set color = "|cffff0000"
			elseif r >= 0.01 then
				/*양수*/
				set color = "|cff00ff00"
			else
				/*0.*/
				set color = "|cffffcc00"
			endif
			/*스탯텍스트*/
			if GetLocalPlayer() == .owner then
				if .format == 0 then
					/*정수*/
					call BlzFrameSetText(P_STAT_VALUE[.index],color+I2S(MathRound(.target.getCalculatedStatValue(.stat_index)))+"|r")
				elseif .format == 1 then
					/*소숫점한개*/
					call BlzFrameSetText(P_STAT_VALUE[.index],color+R2SW(.target.getCalculatedStatValue(.stat_index),1,1)+"|r")
				elseif .format == 2 then
					/*퍼센트*/
					call BlzFrameSetText(P_STAT_VALUE[.index],color+I2S(MathRound(.target.getCalculatedStatValue(.stat_index)*100.))+"%|r")
				endif
			endif
		endmethod
	
		method setTarget takes Unit nt returns nothing
			set .target = nt
		endmethod
	
		/*스탯아이콘 프레임 초기화(최초 1회만 실행)*/
		static method initFrames takes integer index, integer stat_index returns nothing
			local framehandle f = null
			set P_STAT_ITEM[index] = BlzCreateSimpleFrame("CStatIndicatorItem",FRAME_STAT_INDICATOR,index)
			call BlzFrameSetPointPixel(P_STAT_ITEM[index],FRAMEPOINT_TOPLEFT,FRAME_STAT_INDICATOR,FRAMEPOINT_TOPLEFT,/*
				*/P_STAT_ITEM_INSET_HORIZONTAL,/*
				*/-P_STAT_ITEM_OFFSET_Y-(P_STAT_ITEM_HEIGHT*index)-(P_STAT_ITEM_GAP*index)/*
			*/)
			call BlzFrameSetPointPixel(P_STAT_ITEM[index],FRAMEPOINT_BOTTOMRIGHT,FRAME_STAT_INDICATOR,FRAMEPOINT_TOPRIGHT,/*
				*/-P_STAT_ITEM_INSET_HORIZONTAL,/*
				*/-P_STAT_ITEM_OFFSET_Y-(P_STAT_ITEM_HEIGHT*index)-(P_STAT_ITEM_GAP*index)-P_STAT_ITEM_HEIGHT/*
			*/)
			/* 스탯아이템 - 아이콘 */
			set P_STAT_ICON[index] = BlzGetFrameByName("CStatIndicatorItemIcon",index)
			call BlzFrameSetTexture(P_STAT_ICON[index],UDG_STAT_ICON[stat_index],0,true)
			/* 스탯아이템 - 스탯이름 */
			set P_STAT_NAME[index] = BlzGetFrameByName("CStatIndicatorItemName",index)
			call BlzFrameSetText(P_STAT_NAME[index],UDG_STAT_NAME[stat_index])
			/* 스탯아이템 - 스탯값 */
			set P_STAT_VALUE[index] = BlzGetFrameByName("CStatIndicatorItemValue",index)
			/* 스탯아이템 - 밑줄컬러링(fdf에서 안됨)*/
			set f = BlzGetFrameByName("CStatIndicatorItemUnderline",index)
			call BlzFrameSetVertexColor(f,BlzConvertColor(R2I(255*0.25),R2I(255*1.0),R2I(255*0.8),0))
			//
			set f = null
		endmethod
	
		static method create takes integer index, integer stat_index, player owner returns thistype
			local thistype this = GetPlayerId(owner)*P_STAT_COUNTS + index
			set .owner = owner
			set .stat_index = stat_index
			set .index = index
			/*FORMAT*/
			if .stat_index == ENUM_STAT_ATTACK_SPEED then
				set .format = 2
			elseif .stat_index == ENUM_STAT_HPREGEN or /*
				*/.stat_index == ENUM_STAT_MPREGEN or /*
				*/.stat_index == ENUM_STAT_ARMOR_PENET or /*
				*/.stat_index == ENUM_STAT_MAGIC_PENET then
				set .format = 1
			endif
			return this
		endmethod
	
		static method get takes integer pid, integer index returns thistype
			return pid*P_STAT_COUNTS + index
		endmethod
	
		static method onInit takes nothing returns nothing
		endmethod
	
	endstruct
	
	struct StatIndicator extends UI
	
		Unit target = 0

		method refresh takes nothing returns nothing
			local integer i = 0
			/*개별스탯아이콘들 리프레시*/
			loop
				exitwhen i >= P_STAT_COUNTS
				call StatItem.get(this,i).setTarget(.target)
				set i = i + 1
			endloop
		endmethod

		method setTarget takes Unit newTarget returns nothing
			set .target = newTarget
			if .visible_flag then
				call refresh()
			endif
		endmethod
	
		static method keypressCallback takes nothing returns nothing
			local thistype this = getByPlayer(EVT_KEYPRESS_PLAYER)
			if EVT_KEYPRESS_KEY == OSKEY_C and EVT_KEYPRESS_PRESS then
				call switch()
			endif
		endmethod
	
		static method buttonCallback takes nothing returns nothing
			local thistype this = getByPlayer(GetTriggerPlayer())
			if BlzGetTriggerFrame() == P_BTN_MENU then
				call switch()
			elseif BlzGetTriggerFrame() == P_BTN_CLOSE then
				call close()
			endif
		endmethod

		static method getByPlayer takes player p returns thistype
			return getByPlayerRaw(p,ENUM_UI_STAT_INDICATOR)
		endmethod
	
		static method create takes player p returns thistype
			local thistype this = allocate(p,FRAME_STAT_INDICATOR,ENUM_UI_STAT_INDICATOR,CONFIG_INPUT_LAYER_STAT_INDICATOR)
			local integer i = 0
			/*스탯*/
			loop
				exitwhen i >= P_STAT_COUNTS
				call StatItem.create(i,P_STAT_MAPPING[i],p)
				set i = i + 1
			endloop
			return this
		endmethod

		static method initFrames takes nothing returns nothing
			local trigger t = null
			local integer i = 0
			/*버튼들*/
			set P_BTN_MENU = BlzGetFrameByName("CStatIndicatorMenuButton",0)
			set P_BTN_CLOSE = BlzGetFrameByName("CStatIndicatorCloseButton",0)
			/*각 스탯 아이콘들*/
			loop
				exitwhen i >= P_STAT_COUNTS
				call StatItem.initFrames(i,P_STAT_MAPPING[i])
				set i = i + 1
			endloop
			/*버튼클릭 트리거*/
			set t = CreateTrigger()
			call BlzTriggerRegisterFrameEvent(t,P_BTN_MENU,FRAMEEVENT_CONTROL_CLICK)
			call BlzTriggerRegisterFrameEvent(t,P_BTN_CLOSE,FRAMEEVENT_CONTROL_CLICK)
			call TriggerAddCondition(t,function thistype.buttonCallback)
			/*닫기버튼*/
			set t = null
		endmethod

		static method onInit takes nothing returns nothing
			local trigger t = null
			/*단축키 콜백*/
			set t = CreateTrigger()
			call TriggerAddCondition(t,function thistype.keypressCallback)
			call Event.register(t,ENUM_EVENT_KEYPRESS)
			/*스탯인덱스 매핑*/
			set P_STAT_MAPPING[0] = ENUM_STAT_MAXHP
			set P_STAT_MAPPING[1] = ENUM_STAT_HPREGEN
			set P_STAT_MAPPING[2] = ENUM_STAT_MAXMP
			set P_STAT_MAPPING[3] = ENUM_STAT_MPREGEN
			set P_STAT_MAPPING[4] = ENUM_STAT_ATTACK
			set P_STAT_MAPPING[5] = ENUM_STAT_DEFENSE
			set P_STAT_MAPPING[6] = ENUM_STAT_ARMOR_PENET
			set P_STAT_MAPPING[7] = ENUM_STAT_MAGICPOWER
			set P_STAT_MAPPING[8] = ENUM_STAT_RESISTANCE
			set P_STAT_MAPPING[9] = ENUM_STAT_MAGIC_PENET
			set P_STAT_MAPPING[10] = ENUM_STAT_ACCURACY
			set P_STAT_MAPPING[11] = ENUM_STAT_EVASION
			set P_STAT_MAPPING[12] = ENUM_STAT_SPELL_BOOST
			set P_STAT_MAPPING[13] = ENUM_STAT_LUCK
			set P_STAT_MAPPING[14] = ENUM_STAT_RODONG
			set P_STAT_MAPPING[15] = ENUM_STAT_INSIGHT
			set P_STAT_MAPPING[16] = ENUM_STAT_LOVE
			set P_STAT_MAPPING[17] = ENUM_STAT_GREED
			set P_STAT_MAPPING[18] = ENUM_STAT_MOVEMENT_SPEED
			set P_STAT_MAPPING[19] = ENUM_STAT_ATTACK_SPEED
			set P_STAT_MAPPING[20] = ENUM_STAT_ATTACK_RANGE
			set P_STAT_COUNTS = 21
			/**/
			set t = null
		endmethod

	endstruct

endlibrary
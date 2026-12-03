library UI requires User, Frame, Waygate

	globals
		private trigger FRAME_BUTTON_TRIGGER = null
		private hashtable P_HASH = InitHashtable()

		framehandle FRAME_SIMPLEPIVOT = null				//꽉찬화면기준점
		framehandle FRAME_MINIMAP = null						//미니맵
		framehandle FRAME_MINIMAP_BACKDROP = null		//미니맵의 액자
		framehandle FRAME_PORTRAIT = null						//포트레이트
		framehandle FRAME_PORTRAIT_BACKDROP = null	//포트레이트의 액자
		framehandle FRAME_HP_BAR = null							//체력바
		framehandle FRAME_MP_BAR = null							//마나바
		framehandle FRAME_SP_BAR = null							//쉴드게이지
		framehandle FRAME_ABILITY_CONTAINER = null	//스킬창아이콘그룹
		framehandle FRAME_STAT_INDICATOR	= null
		framehandle FRAME_STAT_INDICATOR_BUTTON = null
		framehandle FRAME_EXP_BAR = null
		framehandle FRAME_SLOT_CHANGER = null
		framehandle FRAME_SLOT_CHANGER_BUTTON = null
		framehandle FRAME_POWERUP_UI = null
		framehandle FRAME_POWERUP_UI_BUTTON = null
		framehandle FRAME_WARP_UI = null
		framehandle FRAME_WARP_UI_MINIMAP = null
		framehandle FRAME_UNRIDE_ICON = null
		framehandle FRAME_UNRIDE_ICON_BACKDROP = null
		framehandle FRAME_UNGRAB_ICON = null
		framehandle FRAME_UNGRAB_ICON_BACKDROP = null
		framehandle FRAME_TOAST_POPUP = null
		framehandle FRAME_TOAST_POPUP_THUMB = null
		framehandle FRAME_TOAST_POPUP_TITLE = null
		framehandle FRAME_TOAST_POPUP_TEXT = null
		framehandle FRAME_TRASHCAN = null
		framehandle array FRAME_ABILITY_ICON[10]
		framehandle FRAME_CONTAINER = null
		framehandle FRAME_HP_FILL = null
		framehandle FRAME_HP_TEXT = null
		framehandle FRAME_HP_ICON = null
		framehandle FRAME_MP_FILL = null
		framehandle FRAME_MP_TEXT = null
		framehandle FRAME_MP_ICON = null
		framehandle FRAME_SP_FILL = null
		framehandle FRAME_SP_TEXT = null
		framehandle FRAME_LEVEL_BACKDROP = null
		framehandle FRAME_LEVEL_TEXT = null
		framehandle FRAME_EXP_FILL = null
		framehandle FRAME_EXP_TEXT = null
		framehandle FRAME_NAME = null
		framehandle FRAME_ABILITY_ERROR = null

		private constant integer P_MINIMAP_OFFSET_X =	0 	//전체화면 좌측으로부터
		private constant integer P_MINIMAP_OFFSET_Y =	0			//전체화면 하단으로부터
		private constant integer P_MINIMAP_SIZE =	240
		private constant integer P_MINIMAP_INSET =	16
		// private constant integer P_UNITINFO_WIDTH = 240
		constant integer P_BAR_WIDTH = 720
		private constant integer P_BAR_HEIGHT = 24
		private constant integer P_HP_BAR_OFFSET_Y = 136
		private constant integer P_MP_BAR_OFFSET_Y = 112
		private constant integer P_SP_BAR_OFFSET_Y = 160
		private constant integer P_EXP_BAR_OFFSET_Y = 0
		private constant integer P_EXP_BAR_HEIGHT = 16
		private constant integer P_ABILITY_CONTAINER_WIDTH = 720
		private constant integer P_ABILITY_CONTAINER_HEIGHT = 96
		private constant integer P_ABILITY_CONTAINER_OFFSET_Y = 16
		private constant integer P_ABILITY_ICON_SIZE = 64
		private constant integer P_ABILITY_TOOLTIP_OFFSET_Y = 160
		private constant integer P_PORTRAIT_SIZE = 128
		private constant integer P_PORTRAIT_OFFSET_X = 1920/2 - P_PORTRAIT_SIZE - P_BAR_WIDTH/2	//전체화면 좌상단으로부터
		private constant integer P_PORTRAIT_OFFSET_Y = 1080 - P_PORTRAIT_SIZE - P_EXP_BAR_HEIGHT		//전체화면 좌상단으로부터
		private constant integer P_PORTRAIT_INSET = 16 //포트레이트 액자백드롭 인셋
		private constant integer P_STAT_INDICATOR_OFFSET_X = 0
		private constant integer P_STAT_INDICATOR_OFFSET_Y = 0
		private constant integer P_STAT_INDICATOR_WIDTH = 240+160 /*미니맵사이즈+메뉴버튼 너비*/
		private constant integer P_STAT_INDICATOR_HEIGHT = 1080-P_MINIMAP_SIZE
		private constant integer P_POWERUP_UI_WIDTH = 1000 /*파워업UI 너비*/
		private constant integer P_POWERUP_UI_HEIGHT = 640 /*파워업UI 너비*/
		private constant integer P_POWERUP_UI_OFFSET_Y = 120 /*화면 중앙에서부터*/
		private constant integer P_WARP_UI_SIZE = 704 /*워프UI 프레임 크기*/
		private constant integer P_WARP_UI_OFFSET_Y = 96 /*화면 중앙에서부터*/
		private constant integer P_SLOT_CHANGER_WIDTH = 720//(64*10)+16
		private constant integer P_SLOT_CHANGER_HEIGHT = 240
		private constant integer P_SLOT_CHANGER_OFFSET_Y = 240 /*FROM BOTTOM*/
		private constant integer P_TRASHCAN_WIDTH = 720//(64*10)+16
		private constant integer P_TRASHCAN_HEIGHT = 240
		private constant integer P_TRASHCAN_OFFSET_Y = 240 /*FROM BOTTOM*/
		private constant integer P_MENU_BUTTON_WIDTH = 160
		private constant integer P_MENU_BUTTON_HEIGHT = 40
		private constant integer P_ABILITY_ERROR_OFFSET_Y = 268-96 /*FROM BOTTOM*/
	endglobals

	struct UI

		boolean visible_flag
		integer input_layer
		player owner
		integer ui_type_id
		framehandle container

		static Array array S_CLOSEABLE_LIST

		stub method onVisible takes boolean flag returns nothing
			if flag then
			else
			endif
		endmethod

		stub method refresh takes nothing returns nothing
		endmethod

		static method getPlayerCloseableList takes player p returns Array
			return S_CLOSEABLE_LIST[GetPlayerId(p)]
		endmethod

		method visibleForPlayer takes boolean flag returns nothing
			/*상태가 같으면 무시*/
			if .visible_flag == flag then
				return
			endif
			/*열 때만 인풋레이어 확인*/
			if flag and .input_layer != -1 then
				if User.getCurrentInputLayer(.owner) > .input_layer then
					return
				endif
			endif
			/*소유 플레이어에게 표시*/
			if GetLocalPlayer() == .owner then
				call BlzFrameSetVisible(.container,flag)
			endif
			/*인풋레이어 미사용 UI는 건너뜀*/
			if .input_layer != -1 then
				if flag then
					call User.addInputLayer(.owner,.input_layer)
				else
					call User.removeInputLayer(.owner,.input_layer)
				endif
			endif
			/*열릴 때 갱신+closeui전용 배열에 등록*/
			if flag then
				call refresh()
				call getPlayerCloseableList(.owner).add(this)
			else
				call getPlayerCloseableList(.owner).removeFor(this)
			endif
			set .visible_flag = flag
			/*onVisible 실행(오버라이드가능)*/
			call onVisible(flag)
		endmethod

		method switch takes nothing returns nothing
			call visibleForPlayer(not .visible_flag)
		endmethod
	
		method close takes nothing returns nothing
			call visibleForPlayer(false)
		endmethod

		method open takes nothing returns nothing
			call visibleForPlayer(true)
		endmethod

		static method create takes player owner, framehandle container, integer uiTypeId, integer inputLayer returns thistype
			local thistype this = allocate()
			set .visible_flag = false
			set .input_layer = inputLayer
			set .owner = owner
			set .ui_type_id = uiTypeId
			set .container = container
			call SaveInteger(P_HASH,uiTypeId,GetPlayerId(owner),this)
			return this
		endmethod

		static method getByPlayerRaw takes player p, integer uiTypeId returns thistype
			return thistype(LoadInteger(P_HASH,uiTypeId,GetPlayerId(p)))
		endmethod

		static method initGlobalFrames takes nothing returns nothing
			local framehandle f = null
			local framehandle bf = null
			local integer i = 0
			local real c_inset = Math.px2Size(P_ABILITY_CONTAINER_HEIGHT-P_ABILITY_ICON_SIZE)/2.
			local real c_width = Math.px2Size(P_ABILITY_CONTAINER_WIDTH)-(c_inset*2)
			local real c_cell = c_width/10.
			local real c_padding = c_cell-Math.px2Size(P_ABILITY_ICON_SIZE)
			local trigger t = null
			/*심플피봇*/
			set FRAME_SIMPLEPIVOT = BlzCreateSimpleFrame("CPivot",BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI,0),0)
			call BlzFrameSetAbsPoint(FRAME_SIMPLEPIVOT,FRAMEPOINT_TOPLEFT,-240.0/1800.0,1080./1800.)
			call BlzFrameSetAbsPoint(FRAME_SIMPLEPIVOT,FRAMEPOINT_BOTTOMRIGHT,(1920.0-240.0)/1800.0,0./1800.)
			// call BlzFrameSetSize(FRAME_SIMPLEPIVOT,1920./1800.,1080./1800.)
			call BlzFrameSetEnable(FRAME_SIMPLEPIVOT,false)
			/*미니맵*/
			set FRAME_MINIMAP = BlzGetOriginFrame(ORIGIN_FRAME_MINIMAP,0)
			set FRAME_MINIMAP_BACKDROP = BlzCreateSimpleFrame("CMinimap",BlzGetFrameByName("ConsoleUIBackdrop", 0),0)
			call BlzFrameSetParent(FRAME_MINIMAP,BlzGetFrameByName("ConsoleUIBackdrop", 0))
			call BlzFrameClearAllPoints(FRAME_MINIMAP)
			call BlzFrameSetAbsPoint(FRAME_MINIMAP,FRAMEPOINT_BOTTOMLEFT,/*
				*/(-240.+P_MINIMAP_OFFSET_X+P_MINIMAP_INSET)/1800.,/*
				*/(P_MINIMAP_OFFSET_Y+P_MINIMAP_INSET)/1800./*
			*/)
			call BlzFrameSetAbsPoint(FRAME_MINIMAP,FRAMEPOINT_TOPRIGHT,/*
				*/(-240.+P_MINIMAP_OFFSET_X+P_MINIMAP_SIZE-P_MINIMAP_INSET)/1800.,/*
				*/(P_MINIMAP_OFFSET_Y+P_MINIMAP_SIZE-P_MINIMAP_INSET)/1800./*
			*/)
			call BlzFrameSetAbsPoint(FRAME_MINIMAP_BACKDROP,FRAMEPOINT_TOPLEFT,/*
				*/(-240.+P_MINIMAP_OFFSET_X)/1800.,/*
				*/(P_MINIMAP_OFFSET_Y+P_MINIMAP_SIZE)/1800./*
				*/)
				call BlzFrameSetAbsPoint(FRAME_MINIMAP_BACKDROP,FRAMEPOINT_BOTTOMRIGHT,/*
				*/(-240.+P_MINIMAP_OFFSET_X+P_MINIMAP_SIZE)/1800.,/*
				*/(P_MINIMAP_OFFSET_Y)/1800./*
			*/)
			call BlzFrameSetEnable(FRAME_MINIMAP,true)
			call BlzFrameSetVisible(FRAME_MINIMAP,true)
			/*능력치(C) 메뉴버튼*/
			set FRAME_STAT_INDICATOR_BUTTON = BlzCreateSimpleFrame("CStatIndicatorMenuButton",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],0)
			call BlzFrameSetPoint(FRAME_STAT_INDICATOR_BUTTON,FRAMEPOINT_TOPLEFT,FRAME_MINIMAP_BACKDROP,FRAMEPOINT_TOPRIGHT,0,0)
			call BlzFrameSetSizePixel(FRAME_STAT_INDICATOR_BUTTON,P_MENU_BUTTON_WIDTH,P_MENU_BUTTON_HEIGHT)
			/*단축키 변경(V) 메뉴버튼*/
			set FRAME_SLOT_CHANGER_BUTTON = BlzCreateSimpleFrame("CSlotChangerMenuButton",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],0)
			call BlzFrameSetPoint(FRAME_SLOT_CHANGER_BUTTON,FRAMEPOINT_TOPLEFT,FRAME_STAT_INDICATOR_BUTTON,FRAMEPOINT_BOTTOMLEFT,0,0)
			call BlzFrameSetSizePixel(FRAME_SLOT_CHANGER_BUTTON,P_MENU_BUTTON_WIDTH,P_MENU_BUTTON_HEIGHT)
			/*메뉴(F10)+로그(F12)버튼 살리기*/
			set f = BlzGetFrameByName("UpperButtonBarMenuButton",0)
			call BlzFrameSetVisible(f,true)
			call BlzFrameClearAllPoints(f)
			call BlzFrameSetPoint(f,FRAMEPOINT_TOPLEFT,FRAME_SLOT_CHANGER_BUTTON,FRAMEPOINT_BOTTOMLEFT,0,0)
			call BlzFrameSetSizePixel(f,P_MENU_BUTTON_WIDTH,P_MENU_BUTTON_HEIGHT)
			set bf = f
			set f = BlzGetFrameByName("UpperButtonBarChatButton",0)
			call BlzFrameSetVisible(f,true)
			call BlzFrameClearAllPoints(f)
			call BlzFrameSetPoint(f,FRAMEPOINT_TOPLEFT,bf,FRAMEPOINT_BOTTOMLEFT,0,0)
			call BlzFrameSetSizePixel(f,P_MENU_BUTTON_WIDTH,P_MENU_BUTTON_HEIGHT)
			/*퀘스트+동맹버튼 죽이기*/
			set f = BlzGetFrameByName("UpperButtonBarQuestsButton",0)
			call BlzFrameSetVisible(f,false)
			set f = BlzGetFrameByName("UpperButtonBarAlliesButton",0)
			call BlzFrameSetVisible(f,false)
			/*포트레이트*/
			set FRAME_PORTRAIT_BACKDROP = BlzCreateSimpleFrame("CPortrait",BlzGetOriginFrame(ORIGIN_FRAME_WORLD_FRAME,0),0)
			call BlzFrameSetPoint(FRAME_PORTRAIT_BACKDROP,FRAMEPOINT_TOPLEFT,FRAME_SIMPLEPIVOT,FRAMEPOINT_TOPLEFT,/*
			x*/Math.px2Size(P_PORTRAIT_OFFSET_X),/*
			y*/Math.px2Size(-P_PORTRAIT_OFFSET_Y)/*
			*/)
			call BlzFrameSetPoint(FRAME_PORTRAIT_BACKDROP,FRAMEPOINT_BOTTOMRIGHT,FRAME_SIMPLEPIVOT,FRAMEPOINT_TOPLEFT,/*
			x*/Math.px2Size(P_PORTRAIT_OFFSET_X+P_PORTRAIT_SIZE),/*
			y*/Math.px2Size(-P_PORTRAIT_OFFSET_Y-P_PORTRAIT_SIZE)/*
			*/)
			set FRAME_PORTRAIT = BlzGetOriginFrame(ORIGIN_FRAME_PORTRAIT,0)
			// call BlzFrameSetParent(FRAME_PORTRAIT,BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI,0))
			call BlzFrameSetVisible(FRAME_PORTRAIT,true)
			call BlzFrameClearAllPoints(FRAME_PORTRAIT)
			call BlzFrameSetAbsPoint(FRAME_PORTRAIT,FRAMEPOINT_TOPLEFT,Math.px2Size(P_PORTRAIT_OFFSET_X+P_PORTRAIT_INSET)*0.75,Math.px2Size(-P_PORTRAIT_OFFSET_Y-P_PORTRAIT_INSET+1080))
			call BlzFrameSetAbsPoint(FRAME_PORTRAIT,FRAMEPOINT_BOTTOMRIGHT,Math.px2Size(P_PORTRAIT_SIZE+P_PORTRAIT_OFFSET_X-P_PORTRAIT_INSET)*0.75,Math.px2Size(-P_PORTRAIT_OFFSET_Y+P_PORTRAIT_INSET-P_PORTRAIT_SIZE+1080))
			/*어빌리티박스*/
			set FRAME_ABILITY_CONTAINER = BlzCreateFrameByType("BACKDROP","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
			call BlzFrameSetPoint(FRAME_ABILITY_CONTAINER,FRAMEPOINT_BOTTOMLEFT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,/*
				*/Math.px2Size(-P_ABILITY_CONTAINER_WIDTH/2),Math.px2Size(P_ABILITY_CONTAINER_OFFSET_Y))
			call BlzFrameSetSize(FRAME_ABILITY_CONTAINER,Math.px2Size(P_ABILITY_CONTAINER_WIDTH),Math.px2Size(P_ABILITY_CONTAINER_HEIGHT))
			call BlzFrameSetTexture(FRAME_ABILITY_CONTAINER,"Textures\\Black32.blp",0,true)
			call BlzFrameSetAlpha(FRAME_ABILITY_CONTAINER,128)
			/*어빌아이콘*/
			loop
				exitwhen i >= CONFIG_ABILITY_SIZE
				set FRAME_ABILITY_ICON[i] = BlzCreateFrameByType("BACKDROP","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
				call BlzFrameSetPoint(FRAME_ABILITY_ICON[i],FRAMEPOINT_TOPLEFT,FRAME_ABILITY_CONTAINER,FRAMEPOINT_TOPLEFT,/*
					*/c_inset+(c_padding/2.)+(i*c_cell),/*
					*/Math.px2Size(-(P_ABILITY_CONTAINER_HEIGHT-P_ABILITY_ICON_SIZE)/2))
				call BlzFrameSetSize(FRAME_ABILITY_ICON[i],Math.px2Size(P_ABILITY_ICON_SIZE),Math.px2Size(P_ABILITY_ICON_SIZE))
				call BlzFrameSetTexture(FRAME_ABILITY_ICON[i],"Icons\\BTNBlackIcon.blp",0,true)
				set f = BlzCreateFrame("MyTextLarge",FRAME_ABILITY_ICON[i],0,0)
				call BlzFrameSetAllPoints(f,FRAME_ABILITY_ICON[i])
				if i < 4 then
					call BlzFrameSetText(f,"|cff663333"+UDG_ABILITY_SLOT_NAME[i]+"|r")
				elseif i < 6 then
					call BlzFrameSetText(f,"|cff333366"+UDG_ABILITY_SLOT_NAME[i]+"|r")
				else
					call BlzFrameSetText(f,"|cff336633"+UDG_ABILITY_SLOT_NAME[i]+"|r")
				endif
				call BlzFrameSetTextAlignment(f,TEXT_JUSTIFY_CENTER,TEXT_JUSTIFY_CENTER)
				set i = i + 1
			endloop
			/*내리기 아이콘*/
			set FRAME_UNRIDE_ICON = BlzCreateFrameByType("FRAME","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
			call BlzFrameSetPointPixel(FRAME_UNRIDE_ICON,FRAMEPOINT_BOTTOMRIGHT,FRAME_ABILITY_CONTAINER,FRAMEPOINT_BOTTOMLEFT,-48,0.)
			call BlzFrameSetSizePixel(FRAME_UNRIDE_ICON,48,48)
			set f = BlzCreateFrameByType("BACKDROP","",FRAME_UNRIDE_ICON,"",0)
			call BlzFrameSetAllPoints(f,FRAME_UNRIDE_ICON)
			call BlzFrameSetTexture(f,"ReplaceableTextures\\CommandButtonsDisabled\\DISBTNUnLoad.blp",0,true)
			set FRAME_UNRIDE_ICON_BACKDROP = f
			set bf = f
			set f = BlzCreateFrameByType("BACKDROP","",bf,"",0)
			call BlzFrameSetPoint(f,FRAMEPOINT_TOPLEFT,bf,FRAMEPOINT_TOPLEFT,0.,0.)
			call BlzFrameSetSizePixel(f,20,20)
			call BlzFrameSetTexture(f,"ui\\console\\human\\human-transport-slot.blp",0,true)
			call BlzFrameSetAlpha(f,200)
			set f = BlzCreateFrame("MyText",bf,0,0)
			call BlzFrameSetPoint(f,FRAMEPOINT_TOPLEFT,bf,FRAMEPOINT_TOPLEFT,0.,0.)
			call BlzFrameSetSizePixel(f,20,20)
			call BlzFrameSetTextAlignment(f,TEXT_JUSTIFY_CENTER,TEXT_JUSTIFY_CENTER)
			call BlzFrameSetText(f,"|cffffcc00"+UDG_ABILITY_SLOT_NAME[ENUM_ABILITY_SLOT_UNRIDE]+"|r")
			call Frame.addTooltipSimple(FRAMEPOINT_BOTTOMLEFT,FRAME_UNRIDE_ICON,FRAMEPOINT_TOPLEFT,"내리기|cffffcc00(Z)|r",0.,0.)
			/*일단 숨김*/call BlzFrameSetVisible(FRAME_UNRIDE_ICON,false)
			/*내려놓기 아이콘*/
			set FRAME_UNGRAB_ICON = BlzCreateFrameByType("FRAME","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
			call BlzFrameSetPointPixel(FRAME_UNGRAB_ICON,FRAMEPOINT_BOTTOMRIGHT,FRAME_ABILITY_CONTAINER,FRAMEPOINT_BOTTOMLEFT,0.,0.)
			call BlzFrameSetSizePixel(FRAME_UNGRAB_ICON,48,48)
			set f = BlzCreateFrameByType("BACKDROP","",FRAME_UNGRAB_ICON,"",0)
			call BlzFrameSetAllPoints(f,FRAME_UNGRAB_ICON)
			call BlzFrameSetTexture(f,"ReplaceableTextures\\CommandButtonsDisabled\\DISBTNPickUpItem.blp",0,true)
			set FRAME_UNGRAB_ICON_BACKDROP = f
			set bf = f
			set f = BlzCreateFrameByType("BACKDROP","",bf,"",0)
			call BlzFrameSetPoint(f,FRAMEPOINT_TOPLEFT,bf,FRAMEPOINT_TOPLEFT,0.,0.)
			call BlzFrameSetSizePixel(f,20,20)
			call BlzFrameSetTexture(f,"ui\\console\\human\\human-transport-slot.blp",0,true)
			call BlzFrameSetAlpha(f,200)
			set f = BlzCreateFrame("MyText",bf,0,0)
			call BlzFrameSetPoint(f,FRAMEPOINT_TOPLEFT,bf,FRAMEPOINT_TOPLEFT,0.,0.)
			call BlzFrameSetSizePixel(f,20,20)
			call BlzFrameSetTextAlignment(f,TEXT_JUSTIFY_CENTER,TEXT_JUSTIFY_CENTER)
			call BlzFrameSetText(f,"|cffffcc00"+UDG_ABILITY_SLOT_NAME[ENUM_ABILITY_SLOT_UNGRAB]+"|r")
			call Frame.addTooltipSimple(FRAMEPOINT_BOTTOMLEFT,FRAME_UNGRAB_ICON,FRAMEPOINT_TOPLEFT,"내려놓기|cffffcc00(X)|r",0.,0.)
			/*일단 숨김*/call BlzFrameSetVisible(FRAME_UNGRAB_ICON,false)
			/*능력치(C)*/
			set FRAME_STAT_INDICATOR = BlzCreateSimpleFrame("CStatIndicator",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW],0)
			call BlzFrameSetPointPixel(FRAME_STAT_INDICATOR,FRAMEPOINT_TOPLEFT,FRAME_SIMPLEPIVOT,FRAMEPOINT_TOPLEFT,/*
			*/P_STAT_INDICATOR_OFFSET_X,-P_STAT_INDICATOR_OFFSET_Y/*
			*/)
			call BlzFrameSetPointPixel(FRAME_STAT_INDICATOR,FRAMEPOINT_BOTTOMRIGHT,FRAME_SIMPLEPIVOT,FRAMEPOINT_TOPLEFT,/*
			*/P_STAT_INDICATOR_OFFSET_X+P_STAT_INDICATOR_WIDTH,-P_STAT_INDICATOR_OFFSET_Y-P_STAT_INDICATOR_HEIGHT/*
			*/)
			call BlzFrameSetVisible(FRAME_STAT_INDICATOR,false)
			/*체력바 마나바*/
			set FRAME_HP_BAR = BlzCreateFrameByType("FRAME","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
			call BlzFrameSetPoint(FRAME_HP_BAR,FRAMEPOINT_BOTTOMLEFT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,/*
				*/Math.px2Size(-P_BAR_WIDTH/2),Math.px2Size(P_HP_BAR_OFFSET_Y))
			call BlzFrameSetSize(FRAME_HP_BAR,Math.px2Size(P_BAR_WIDTH),Math.px2Size(P_BAR_HEIGHT))
			set f = BlzCreateFrameByType("BACKDROP","",FRAME_HP_BAR,"",0)
			call BlzFrameSetTexture(f,"ReplaceableTextures\\teamcolor\\teamcolor10.blp",0,true)
			call BlzFrameSetAlpha(f,96)
			call BlzFrameSetAllPoints(f,FRAME_HP_BAR)
			set FRAME_MP_BAR = BlzCreateFrameByType("FRAME","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
			call BlzFrameSetPoint(FRAME_MP_BAR,FRAMEPOINT_BOTTOMLEFT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,/*
				*/Math.px2Size(-P_BAR_WIDTH/2),Math.px2Size(P_MP_BAR_OFFSET_Y))
			call BlzFrameSetSize(FRAME_MP_BAR,Math.px2Size(P_BAR_WIDTH),Math.px2Size(P_BAR_HEIGHT))
			set f = BlzCreateFrameByType("BACKDROP","",FRAME_MP_BAR,"",0)
			call BlzFrameSetTexture(f,"ReplaceableTextures\\teamcolor\\teamcolor13.blp",0,true)
			call BlzFrameSetAlpha(f,96)
			call BlzFrameSetAllPoints(f,FRAME_MP_BAR)
			set FRAME_SP_BAR = BlzCreateFrameByType("FRAME","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
			call BlzFrameSetPoint(FRAME_SP_BAR,FRAMEPOINT_BOTTOMLEFT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,/*
				*/Math.px2Size(-P_BAR_WIDTH/2),Math.px2Size(P_SP_BAR_OFFSET_Y))
			call BlzFrameSetSize(FRAME_SP_BAR,Math.px2Size(P_BAR_WIDTH),Math.px2Size(P_BAR_HEIGHT/2))
			set f = BlzCreateFrameByType("BACKDROP","",FRAME_SP_BAR,"",0)
			call BlzFrameSetTexture(f,"ReplaceableTextures\\teamcolor\\teamcolor15.blp",0,true)
			call BlzFrameSetAlpha(f,96)
			call BlzFrameSetAllPoints(f,FRAME_SP_BAR)
			/*경험치바*/
			set FRAME_EXP_BAR = BlzCreateFrameByType("FRAME","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
			call BlzFrameSetPoint(FRAME_EXP_BAR,FRAMEPOINT_BOTTOMLEFT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,/*
				*/Math.px2Size(-P_BAR_WIDTH/2),Math.px2Size(P_EXP_BAR_OFFSET_Y))
			call BlzFrameSetSize(FRAME_EXP_BAR,Math.px2Size(P_BAR_WIDTH),Math.px2Size(P_EXP_BAR_HEIGHT))
			set f = BlzCreateFrameByType("BACKDROP","",FRAME_EXP_BAR,"",0)
			call BlzFrameSetTexture(f,"ReplaceableTextures\\teamcolor\\teamcolor03.blp",0,true)
			call BlzFrameSetAlpha(f,96)
			call BlzFrameSetAllPoints(f,FRAME_EXP_BAR)
			/*스탯UI*/
			/*컨테이너*/
			set FRAME_CONTAINER = BlzCreateFrameByType("FRAME","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_BASIC],"",0)
			call BlzFrameSetPoint(FRAME_CONTAINER,FRAMEPOINT_BOTTOMLEFT,FRAME_ORIGIN,FRAMEPOINT_BOTTOMLEFT,0.,0.)
			/*체력바 마나바*/
			set FRAME_HP_FILL = BlzCreateFrameByType("BACKDROP","",FRAME_HP_BAR,"",0)
			call BlzFrameSetPoint(FRAME_HP_FILL,FRAMEPOINT_BOTTOMLEFT,FRAME_HP_BAR,FRAMEPOINT_BOTTOMLEFT,0.,0.)
			call BlzFrameSetTexture(FRAME_HP_FILL,"replaceabletextures\\teamcolor\\teamcolor06.blp",0,true)
			set FRAME_HP_TEXT = BlzCreateFrame("MyText",FRAME_HP_BAR,0,0)
			call BlzFrameSetAllPoints(FRAME_HP_TEXT,FRAME_HP_BAR)
			call BlzFrameSetTextAlignment(FRAME_HP_TEXT,TEXT_JUSTIFY_CENTER,TEXT_JUSTIFY_CENTER)
			set FRAME_HP_ICON = BlzCreateFrameByType("BACKDROP","",FRAME_HP_FILL,"",0)
			call BlzFrameSetPoint(FRAME_HP_ICON,FRAMEPOINT_TOPLEFT,FRAME_HP_TEXT,FRAMEPOINT_TOPLEFT,Math.px2Size(P_BAR_HEIGHT-20)/2,-Math.px2Size(P_BAR_HEIGHT-20)/2)
			call BlzFrameSetSize(FRAME_HP_ICON,Math.px2Size(20),Math.px2Size(20))
			call BlzFrameSetTexture(FRAME_HP_ICON,UDG_STAT_ICON[ENUM_STAT_MAXHP],0,true)
			set FRAME_MP_FILL = BlzCreateFrameByType("BACKDROP","",FRAME_MP_BAR,"",0)
			call BlzFrameSetPoint(FRAME_MP_FILL,FRAMEPOINT_BOTTOMLEFT,FRAME_MP_BAR,FRAMEPOINT_BOTTOMLEFT,0.,0.)
			call BlzFrameSetTexture(FRAME_MP_FILL,"replaceabletextures\\teamcolor\\teamcolor01.blp",0,true)
			set FRAME_MP_TEXT = BlzCreateFrame("MyText",FRAME_MP_BAR,0,0)
			call BlzFrameSetAllPoints(FRAME_MP_TEXT,FRAME_MP_BAR)
			call BlzFrameSetTextAlignment(FRAME_MP_TEXT,TEXT_JUSTIFY_CENTER,TEXT_JUSTIFY_CENTER)
			set FRAME_MP_ICON = BlzCreateFrameByType("BACKDROP","",FRAME_MP_FILL,"",0)
			call BlzFrameSetPoint(FRAME_MP_ICON,FRAMEPOINT_TOPLEFT,FRAME_MP_TEXT,FRAMEPOINT_TOPLEFT,Math.px2Size(P_BAR_HEIGHT-20)/2,-Math.px2Size(P_BAR_HEIGHT-20)/2)
			call BlzFrameSetSize(FRAME_MP_ICON,Math.px2Size(20),Math.px2Size(20))
			call BlzFrameSetTexture(FRAME_MP_ICON,UDG_STAT_ICON[ENUM_STAT_MAXMP],0,true)
			set FRAME_SP_FILL = BlzCreateFrameByType("BACKDROP","",FRAME_SP_BAR,"",0)
			call BlzFrameSetPoint(FRAME_SP_FILL,FRAMEPOINT_BOTTOMLEFT,FRAME_SP_BAR,FRAMEPOINT_BOTTOMLEFT,0.,0.)
			call BlzFrameSetTexture(FRAME_SP_FILL,"replaceabletextures\\teamcolor\\teamcolor19.blp",0,true)
			set FRAME_SP_TEXT = BlzCreateFrame("MyTextSmall",FRAME_SP_BAR,0,0)
			call BlzFrameSetAllPoints(FRAME_SP_TEXT,FRAME_SP_BAR)
			call BlzFrameSetTextAlignment(FRAME_SP_TEXT,TEXT_JUSTIFY_CENTER,TEXT_JUSTIFY_CENTER)
			/*경험치바*/
			set FRAME_EXP_FILL = BlzCreateFrameByType("BACKDROP","",FRAME_CONTAINER,"",0)
			call BlzFrameSetPoint(FRAME_EXP_FILL,FRAMEPOINT_BOTTOMLEFT,FRAME_EXP_BAR,FRAMEPOINT_BOTTOMLEFT,0.,0.)
			call BlzFrameSetTexture(FRAME_EXP_FILL,"replaceabletextures\\teamcolor\\teamcolor15.blp",0,true)
			call BlzFrameSetPoint(FRAME_EXP_FILL,FRAMEPOINT_TOPRIGHT,FRAME_EXP_BAR,FRAMEPOINT_TOPLEFT,Math.px2Size(P_BAR_WIDTH)*0.5,0.)
			set FRAME_EXP_TEXT = BlzCreateFrame("MyTextSmall",FRAME_CONTAINER,0,0)
			call BlzFrameSetPoint(FRAME_EXP_TEXT,FRAMEPOINT_BOTTOM,FRAME_EXP_BAR,FRAMEPOINT_BOTTOM,0.,0.)
			call BlzFrameSetTextAlignment(FRAME_EXP_TEXT,TEXT_JUSTIFY_BOTTOM,TEXT_JUSTIFY_CENTER)
			call BlzFrameSetText(FRAME_EXP_TEXT,"0%")
			/*레벨*/
			set FRAME_LEVEL_BACKDROP = BlzCreateFrameByType("BACKDROP","",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW],"",0)
			call BlzFrameSetTexture(FRAME_LEVEL_BACKDROP,"ui\\console\\human\\human-transport-slot.blp",0,true)
			set FRAME_LEVEL_TEXT	= BlzCreateFrame("MyText",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW],0,0)
			call BlzFrameSetPoint(FRAME_LEVEL_TEXT,FRAMEPOINT_BOTTOMRIGHT,FRAME_EXP_BAR,FRAMEPOINT_BOTTOMLEFT,0.,0.)
			call BlzFrameSetAllPoints(FRAME_LEVEL_BACKDROP,FRAME_LEVEL_TEXT)
			call BlzFrameSetTextAlignment(FRAME_LEVEL_TEXT,TEXT_JUSTIFY_BOTTOM,TEXT_JUSTIFY_RIGHT)
			/*파워업 UI*/
			set FRAME_POWERUP_UI = BlzCreateSimpleFrame("CPowerupUI",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW],0)
			call BlzFrameSetPointPixel(FRAME_POWERUP_UI,FRAMEPOINT_TOPLEFT,FRAME_ORIGIN,FRAMEPOINT_CENTER,-P_POWERUP_UI_WIDTH/2,P_POWERUP_UI_OFFSET_Y+(P_POWERUP_UI_HEIGHT/2))
			call BlzFrameSetPointPixel(FRAME_POWERUP_UI,FRAMEPOINT_BOTTOMRIGHT,FRAME_ORIGIN,FRAMEPOINT_CENTER,P_POWERUP_UI_WIDTH/2,P_POWERUP_UI_OFFSET_Y+(-P_POWERUP_UI_HEIGHT/2))
			call BlzFrameSetVisible(FRAME_POWERUP_UI,false)
			/*파워업 UI 버튼*/
			set FRAME_POWERUP_UI_BUTTON = BlzCreateSimpleFrame("CPowerupUIButton",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW],0)
			call BlzFrameSetPointPixel(FRAME_POWERUP_UI_BUTTON,FRAMEPOINT_BOTTOMRIGHT,FRAME_SIMPLEPIVOT,FRAMEPOINT_BOTTOMRIGHT,-16,16)
			/*슬롯체인저*/
			set FRAME_SLOT_CHANGER = BlzCreateSimpleFrame("CSlotChanger",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW],0)
			call BlzFrameSetPointPixel(FRAME_SLOT_CHANGER,FRAMEPOINT_TOPLEFT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,-P_SLOT_CHANGER_WIDTH/2,P_SLOT_CHANGER_HEIGHT+P_SLOT_CHANGER_OFFSET_Y)
			call BlzFrameSetPointPixel(FRAME_SLOT_CHANGER,FRAMEPOINT_BOTTOMRIGHT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,P_SLOT_CHANGER_WIDTH/2,P_SLOT_CHANGER_OFFSET_Y)
			call BlzFrameSetVisible(FRAME_SLOT_CHANGER,false)
			/*워프 UI*/
			set FRAME_WARP_UI = BlzCreateSimpleFrame("CWarpUI",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW],0)
			call BlzFrameSetPointPixel(FRAME_WARP_UI,FRAMEPOINT_TOPLEFT,FRAME_ORIGIN,FRAMEPOINT_CENTER,-P_WARP_UI_SIZE/2,P_WARP_UI_SIZE/2 + P_WARP_UI_OFFSET_Y)
			call BlzFrameSetPointPixel(FRAME_WARP_UI,FRAMEPOINT_BOTTOMRIGHT,FRAME_ORIGIN,FRAMEPOINT_CENTER,P_WARP_UI_SIZE/2,-P_WARP_UI_SIZE/2 + P_WARP_UI_OFFSET_Y)
			set FRAME_WARP_UI_MINIMAP = BlzGetFrameByName("CWarpUIMinimap",0)
			call BlzFrameSetTexture(FRAME_WARP_UI_MINIMAP,"war3mapmapmap.blp",0,true)
			call BlzFrameSetVisible(FRAME_WARP_UI,false)
			/*토스트팝업*/
			set FRAME_TOAST_POPUP = BlzCreateFrame("CToastPopup",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_POPUP],0,0)
			call BlzFrameSetPointPixel(FRAME_TOAST_POPUP,FRAMEPOINT_TOP,FRAME_ORIGIN,FRAMEPOINT_TOP,0,32)
			set FRAME_TOAST_POPUP_THUMB = BlzGetFrameByName("CToastPopupThumb",0)
			set FRAME_TOAST_POPUP_TITLE = BlzGetFrameByName("CToastPopupTitle",0)
			set FRAME_TOAST_POPUP_TEXT = BlzGetFrameByName("CToastPopupText",0)
			call BlzFrameSetVisible(FRAME_TOAST_POPUP,false)
			/*쓰레기통*/
			set FRAME_TRASHCAN = BlzCreateSimpleFrame("CTrashcan",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW],0)
			call BlzFrameSetPointPixel(FRAME_TRASHCAN,FRAMEPOINT_TOPLEFT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,-P_TRASHCAN_WIDTH/2,P_TRASHCAN_HEIGHT+P_TRASHCAN_OFFSET_Y)
			call BlzFrameSetPointPixel(FRAME_TRASHCAN,FRAMEPOINT_BOTTOMRIGHT,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,P_TRASHCAN_WIDTH/2,P_TRASHCAN_OFFSET_Y)
			call BlzFrameSetVisible(FRAME_TRASHCAN,false)
			/*어빌리티 에러*/
			set FRAME_ABILITY_ERROR = BlzCreateFrame("MyText",FRAME_GAME_UI[CONFIG_FRAME_LEVEL_POPUP],0,0)
			call BlzFrameSetPoint(FRAME_ABILITY_ERROR,FRAMEPOINT_BOTTOM,FRAME_ORIGIN,FRAMEPOINT_BOTTOM,0.,Math.px2Size(P_ABILITY_ERROR_OFFSET_Y))
			call BlzFrameSetTextAlignment(FRAME_ABILITY_ERROR,TEXT_JUSTIFY_BOTTOM,TEXT_JUSTIFY_CENTER)
			/*외부프레임*/
			// call NPCUI.init(FRAME_GAME_UI[CONFIG_FRAME_LEVEL_WINDOW])
			/*핸들프리*/
			set bf = null
			set f = null
			set t = null
		endmethod

		private static method onInit takes nothing returns nothing
			local integer i = 0
			loop
				exitwhen i >= CONFIG_PLAYER_MAX
				set S_CLOSEABLE_LIST[i] = Array.create()
				set i = i + 1
			endloop
		endmethod

	endstruct

	struct IconFrame

	endstruct

	struct BuffIcon extends IconFrame

	endstruct

	//! import "AbilityIcon.j"

endlibrary

//! import "CloseUI.j"
//! import "StatIndicator.j"
//! import "SlotChanger.j"
//! import "ExtraAbilityIcon.j"
//! import "Scouter.j"
//! import "CameraSetup.j"
//! import "BuffIndicator.j"
//! import "ToastPopup.j"
//! import "Trashcan.j"

library UIManager requires PowerupUI

	struct UIManager extends array


		private static boolean FLAG_FRAME = false
		
		Unit target
		StatIndicator stat_indicator
		SlotChanger slot_changer
		PowerupUI powerup_ui

		timer main_timer
		
		real ability_error_lifespan 

		method operator owner takes nothing returns player
			return Player(this)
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

		method refreshStatIconsTarget takes nothing returns nothing
			call stat_indicator.setTarget(.target)
		endmethod

		method refreshStatIcons takes nothing returns nothing
			call stat_indicator.refresh()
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
			call refreshStatIcons()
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
			call refreshStatIconsTarget()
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
			call CloseUI.create(p)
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
			set t = CreateTrigger()
			call Event.register(t,ENUM_EVENT_ERROR)
			call TriggerAddCondition(t,function thistype.errorCallback)
			set t = CreateTrigger()
			call Event.register(t,ENUM_EVENT_ABILITY_UI_REFRESH)
			call TriggerAddCondition(t,function thistype.refreshCond)
			//
			set t = CreateTrigger()
			call Event.register(t,ENUM_EVENT_ITEM_DESTROY)
			call TriggerAddCondition(t,function thistype.itemDestroyRespond)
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
		endmethod

	endstruct

endlibrary
//! import "Monster.j"
//! import "Waygate.j"
//! import "Gatherable.j"
//! import "Landmark.j"
//! import "MonsterCamp.j"
//! import "MonsterReward.j"

library Biome requires MonsterCamp, Powerup

  globals
    private hashtable P_TABLE = InitHashtable()
    private constant real P_HEAL_TICK = 0.5
    private constant real P_HEAL_PER_SEC = 0.15
    private constant real P_HEAL_RADIUS = 768
    private constant string P_FX_HEAL = "Abilities/Spells/Other/ANrm/ANrmTarget.mdl"
    private constant integer array P_FX_INSTANCE
  endglobals

  struct Biome

    integer biome_type = -1
    integer biome_level = 0
    thistype next_biome = 0 /*특정조건 만족 시 개방할 다음 바이옴*/
    boolean is_awake = false
    rect camp_rect = null
    rect boss_rect = null

    MonsterCamp camp = 0
    Boss boss = 0
    Landmark landmark = 0

    timer heal_timer = null /*시작*/

    method createBoss takes nothing returns nothing
      if .boss_rect == null then
        return
      endif
      // if .biome_type == ENUM_BIOME_MOUNTAIN then
      if .biome_type == ENUM_BIOME_UNDEAD then
        /*임시*/set .boss = BossB001.create(.biome_level*2+10,GetRectCenterX(.boss_rect),GetRectCenterY(.boss_rect))
      else
        /*임시*/set .boss = BossB000.create(.biome_level*2+10,GetRectCenterX(.boss_rect),GetRectCenterY(.boss_rect))
      endif
      /*보스존활성화*/
      call createWarpDestination(GetRectCenterX(.boss_rect),GetRectMinY(.boss_rect)+1024)
    endmethod

    method createLandmark takes nothing returns Landmark
      local real lx = 0.
      local real ly = 0.
      if .camp_rect == null then
        return 0
      endif
      set lx = GetRectCenterX(.camp_rect)
      set ly = GetRectCenterY(.camp_rect)
      set .landmark = Landmark.create(this,.biome_type,biome_level,lx,ly)
      return .landmark
    endmethod

    method createMonsterCamp takes nothing returns MonsterCamp
      if .camp_rect == null then
        return 0
      endif
      set .camp = MonsterCamp.create(.biome_level, .biome_type, .camp_rect)
      /*최초생성시 몬스터 일부 생성*/
      call .camp.spawn()
      call .camp.spawn()
      call .camp.spawn()
      call .camp.spawn()
      /**/
      return .camp
    endmethod

    method createWaygate takes real x, real y returns Waygate
      local Waygate newGate = Waygate.create(x,y)
      return newGate
    endmethod

    method createWarpDestination takes real x, real y returns WarpDestination
      local WarpDestination newDest = WarpDestination.create(x,y)
      return newDest
    endmethod

    /*최초에는 휴면상태임(캠프, 재건 건축물, 보스 등이 생성되지 않은 상태)*/
    /*이전 바이옴에서 특정 조건을 달성할 때 해당 메서드를 이용해서 활성화하면될듯*/
    method awake takes nothing returns nothing
      set .is_awake = true
      /*캠프활성화*/
      if .camp_rect != null then
        /*워프도착지 활성화*/
        if .biome_type == ENUM_BIOME_STARTER then
          /*시작마을이면 워프위치 좀 더 옮기기*/
          call createWarpDestination(GetRectCenterX(.camp_rect),GetRectMinY(.camp_rect)+1024+768)
        else 
          call createWarpDestination(GetRectCenterX(.camp_rect),GetRectMinY(.camp_rect)+1024)
        endif
        /*몬스터캠프생성*/
        call createMonsterCamp()
        /*랜드마크 생성*/
        call createLandmark()
      endif
    endmethod

    static method healHero takes nothing returns nothing
      local thistype this = Timer.getData(GetExpiredTimer())
      local integer i = 0
      local Unit target = 0
      loop
        exitwhen i >= CONFIG_PLAYER_MAX
        set target = User.getFocusUnit(Player(i))
        if target > 0 and target.inRange(GetRectCenterX(.camp_rect),GetRectCenterY(.camp_rect),P_HEAL_RADIUS) then
          set target.hp = target.hp + target.maxhp*P_HEAL_PER_SEC
          set target.mp = target.mp + target.maxmp*P_HEAL_PER_SEC
          /*회복이펙트*/
          if P_FX_INSTANCE[i] <= 0 then
            set P_FX_INSTANCE[i] = Effect.createAttatched(P_FX_HEAL,target.origin_unit,"origin")
          endif
        else
          /*회복이펙트제거*/
          if P_FX_INSTANCE[i] > 0 then
            call Effect(P_FX_INSTANCE[i]).kill()
            set P_FX_INSTANCE[i] = 0
          endif
        endif
        set i = i + 1
      endloop
    endmethod

    method startHealTimer takes nothing returns nothing
      if .heal_timer == null then
        set .heal_timer = Timer.new(this)
      endif
      call Timer.start(.heal_timer,P_HEAL_TICK,true,function thistype.healHero)
    endmethod

    method giveLandmarkPowerup takes nothing returns nothing
      local integer i = 0
      local Landmark landmark = Landmark(EVT_LANDMARK_REBUILD_LANDMARK)
      local integer biomeType = landmark.biome_type
      local Unit targetUnit = 0
      /*기본적으로 모든 플레이어에게 준다.*/
      loop
        exitwhen i >= CONFIG_PLAYER_MAX
        set targetUnit = User.getFocusUnit(Player(i))
        if targetUnit > 0 then
          if biomeType == ENUM_BIOME_STARTER then
            call PowerupManager(i).addPowerup(Powerup.create(ENUM_POWERUP_TYPE_DRESSUP,0))
          else
            call PowerupManager(i).addPowerup(Powerup.create(ENUM_POWERUP_TYPE_LANDMARK,biomeType))
          endif
        endif
        set i = i + 1
      endloop
    endmethod

    /*임의의 유닛이 랜드마크 재건을 시작함*/
    method landmarkRebuildStart takes Unit caster returns nothing
      /*캠프전투태세*/
      call .camp.encount(caster)
    endmethod

    /*랜드마크 재건이 완료됨*/
    method landmarkRebuildComplete takes Unit caster returns nothing
      /*다음 바이옴 깨우기*/
      if .next_biome > 0 then
        call .next_biome.awake()
      endif
      /*캠프몹 싹쓸이*/
      call .camp.rebuild()
      /*TODO 캠프 강화 알림*/
      if .biome_type == ENUM_BIOME_STARTER then
        call ToastPopup.showAll("textures/help/help_01.blp","파워업 획득: 우측 하단 버튼을 확인해주세요.","",gg_snd_ItemReceived)
        call startHealTimer()
      else
        call ToastPopup.showAll("replaceabletextures/commandbuttons/btnrallypoint.blp","지역 재건 완료: "+UDG_BIOME_NAME[.biome_type],"",gg_snd_QuestCompleted)
      endif
      /*파워업뿌리기*/
      call giveLandmarkPowerup()
      /*보스생성*/
      call createBoss()
    endmethod

    method initDefault takes nothing returns nothing
      /*차원문은 버그 등으로 잘못 들어갔을 때 대비해서 미리 깔아놔야합니다.*/
      if .camp_rect != null then
        call createWaygate(GetRectMaxX(.camp_rect)-1280,GetRectMinY(.camp_rect)+1280)
      endif
      if .boss_rect != null then
        call createWaygate(GetRectMaxX(.boss_rect)-1280,GetRectMinY(.boss_rect)+1280)
      endif
    endmethod

    static method create takes integer biomeType, integer biomeLevel, rect campRect, rect bossRect returns thistype
      local thistype this = allocate()
      set .biome_type = biomeType
      set .biome_level = biomeLevel
      set .camp_rect = campRect
      set .boss_rect = bossRect
      /**/
      call initDefault()
      /**/
      return this
    endmethod

    method destroy takes nothing returns nothing
      call Timer.release(.heal_timer)
    endmethod

    static method landmarkRebuildStartCallback takes nothing returns nothing
      local Landmark landmark = EVT_LANDMARK_REBUILD_LANDMARK
      local Unit caster = EVT_LANDMARK_REBUILD_UNIT
      local thistype this = 0
      if landmark > 0 and caster > 0 then
        set this = thistype(landmark.biome_id)
        call landmarkRebuildStart(caster)
      else
        return
      endif
    endmethod

    static method landmarkRebuildCompleteCallback takes nothing returns nothing
      local Landmark landmark = EVT_LANDMARK_REBUILD_LANDMARK
      local thistype this = 0
      if landmark > 0 then
        set this = thistype(landmark.biome_id)
        call landmarkRebuildComplete(EVT_LANDMARK_REBUILD_UNIT)
      else
        return
      endif
    endmethod

    static method init takes nothing returns nothing
      local thistype newBiome = 0
      local thistype prevBiome
      local trigger t = null
      /*의존성*/
      call Waygate.init()
      call MonsterCamp.init()
      call MonsterReward.init()
      call Landmark.init()
      /*콜백 - 랜드마크재건시작*/
      set t = CreateTrigger()
      call Event.register(t,ENUM_EVENT_LANDMARK_REBUILD_START)
      call TriggerAddCondition(t,function thistype.landmarkRebuildStartCallback)
      /*콜백 - 랜드마크재건완료*/
      set t = CreateTrigger()
      call Event.register(t,ENUM_EVENT_LANDMARK_REBUILD_COMPLETE)
      call TriggerAddCondition(t,function thistype.landmarkRebuildCompleteCallback)
      /*초기바이옴(임시)*/
      /*시작마을*/
      set newBiome = Biome.create(ENUM_BIOME_STARTER,1,UDG_RECT_RECT[ENUM_RECT_11],null)
			call newBiome.awake()
      set prevBiome = newBiome
      /*숲*/
      set newBiome = Biome.create(ENUM_BIOME_FOREST,5,UDG_RECT_RECT[ENUM_RECT_12],null/* UDG_RECT_RECT[ENUM_RECT_7] */)
      set prevBiome.next_biome = newBiome
      set prevBiome = newBiome
      /*산지*/
      set newBiome = Biome.create(ENUM_BIOME_MOUNTAIN,10,UDG_RECT_RECT[ENUM_RECT_13],UDG_RECT_RECT[ENUM_RECT_8])
			set prevBiome.next_biome = newBiome
      set prevBiome = newBiome
      /*화산*/
      set newBiome = Biome.create(ENUM_BIOME_VOLCANIC,15,UDG_RECT_RECT[ENUM_RECT_14],null/* UDG_RECT_RECT[ENUM_RECT_9] */)
			set prevBiome.next_biome = newBiome
      set prevBiome = newBiome
      /*언데드*/
      set newBiome = Biome.create(ENUM_BIOME_UNDEAD,20,UDG_RECT_RECT[ENUM_RECT_15],UDG_RECT_RECT[ENUM_RECT_10])
			set prevBiome.next_biome = newBiome
      /**/
      set t = null
    endmethod

  endstruct

endlibrary
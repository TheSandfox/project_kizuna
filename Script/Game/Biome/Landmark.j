library Landmark requires Workable

  globals
    private constant string P_EVOLVE_FX = "Objects/Spawnmodels/NightElf/NEDeathMedium/NEDeath.mdl"
    private constant string P_FX_GUIDE = "Abilities/Spells/Other/Aneu/AneuCaster.mdl"

    private constant integer P_HP_BASE = 160
    private constant integer P_HP_PER_LEVEL = 200

    private constant real P_REDUCE_PROGRESS_TIMEOUT = 2.0 /*재건 중단 후 해당 시간이 경과하면 재건률감소*/
    private constant real P_REDUCE_PROGRESS_TICK = 0.25
    private constant real P_REDUCE_PROGRESS_PER_SEC = 0.1 /*초당손실률1.0=100%*/
  endglobals

  struct Landmark extends Workable

    integer biome_id = 0
    integer biome_type = 0

    timer reduce_progress_timer = null
    boolean reduce_progress_running = false
    real reduce_progress_timeout = 0./*감소타이머 작동까지 남은 시간*/

    method syncBar takes nothing returns nothing
      call BlzSetUnitMaxHP(.origin_unit,.progress_max)
      if .progress <= 1.0 then
        call SetUnitState(.origin_unit,UNIT_STATE_LIFE,1.0)
      else
        call SetUnitState(.origin_unit,UNIT_STATE_LIFE,.progress)
      endif
    endmethod

    method stopReduceTimer takes nothing returns nothing
      // call BJDebugMsg("감소타이머 정지")
      call Timer.pause(.reduce_progress_timer)
      set .reduce_progress_running = false
    endmethod

    static method reduceProgressCallback takes nothing returns nothing
      local thistype this = Timer.getData(GetExpiredTimer())
      /*재건중단상태에서 재건률 감소*/
      if .reduce_progress_timeout <= 0. and .progress > 0 then
        set .progress = .progress - R2I(I2R(.progress_max)*P_REDUCE_PROGRESS_PER_SEC*P_REDUCE_PROGRESS_TICK)
        if .progress <= 0 then
          set .progress = 0
          call syncBar()
          call stopReduceTimer()
          return
        endif
        call syncBar()
      endif
      set .reduce_progress_timeout = .reduce_progress_timeout - P_REDUCE_PROGRESS_TICK
      if .reduce_progress_timeout < 0. then
        set .reduce_progress_timeout = 0.
      endif
    endmethod

    method startReduceTimer takes nothing returns nothing
      set .reduce_progress_running = true
      call Timer.start(.reduce_progress_timer,P_REDUCE_PROGRESS_TICK,true,function thistype.reduceProgressCallback)
    endmethod

    method onProgressStart takes Unit caster returns nothing
      set EVT_LANDMARK_REBUILD_UNIT = caster /*재건하는놈*/
      set EVT_LANDMARK_REBUILD_LANDMARK = this /*랜드마크 인스턴스*/
      call Event.activate(ENUM_EVENT_LANDMARK_REBUILD_START)
    endmethod

    method onProgressComplete takes Unit caster returns nothing
      /*스킨바꾸기(바이옴에맞게)*/
      call BlzSetUnitSkin(.origin_unit,UDG_BIOME_LANDMARK_EVOLVE_ID[.biome_type])
      /*무적 다시 추가(체력바가리기)*/
      call UnitAddAbility(.origin_unit,'Avul')
      /*진화이펙트*/
      call Effect.create(P_EVOLVE_FX,.x,.y,0.,270.).kill()
      /*재건률 감소할 일 없어서 타이머 정지*/
      call Timer.pause(.reduce_progress_timer)
      /*재건완료 콜백 실행*/
      set EVT_LANDMARK_REBUILD_UNIT = caster /*재건하는놈*/
      set EVT_LANDMARK_REBUILD_LANDMARK = this /*랜드마크 인스턴스*/
      call Event.activate(ENUM_EVENT_LANDMARK_REBUILD_COMPLETE)
    endmethod

    method onProgress takes nothing returns nothing
      set .reduce_progress_timeout = P_REDUCE_PROGRESS_TIMEOUT
      if not .reduce_progress_running then
        call startReduceTimer()
      endif
    endmethod

    static method create takes integer biomeId, integer biomeType, integer biomeLevel, real x, real y returns thistype
      local integer unitId = UDG_BIOME_LANDMARK_ID[biomeType]
      local integer newProgress = P_HP_BASE + P_HP_PER_LEVEL * biomeLevel
			local thistype this = allocate(unitId,newProgress,x,y)
      /*바이옴id동기화*/
      set .biome_id = biomeId
      set .biome_type = biomeType
      /*무적제거(체력표시해야돼서)*/ 
      call UnitRemoveAbility(.origin_unit,'Avul')
      /*재건률 감소 타이머*/
      set .reduce_progress_timer = Timer.new(this)
      set .reduce_progress_running = false
      call startReduceTimer()
      /*일단 체력바 동기화*/
      call syncBar()
      /*시작마을 랜드마크인 경우 강조표시*/
      call Effect.create(P_FX_GUIDE,.x,.y,125.,270.).setScale(2.0).setDuration(10.0)
      /**/
			return this
		endmethod

    method onDestroy takes nothing returns nothing
      /*타이머제거*/
      call Timer.release(.reduce_progress_timer)
      set .reduce_progress_timer = null
    endmethod

    static method init takes nothing returns nothing

    endmethod

  endstruct

endlibrary
library Gatherable requires Workable

  globals
    private constant string P_EVOLVE_FX = "Objects/Spawnmodels/NightElf/NEDeathMedium/NEDeath.mdl"

    private constant integer P_HP_BASE = 120
    private constant integer P_HP_PER_LEVEL = 200

    private constant real P_REDUCE_PROGRESS_TIMEOUT = 2.0 /*채집 중단 후 해당 시간이 경과하면 채집률감소*/
    private constant real P_REDUCE_PROGRESS_TICK = 0.25
    private constant real P_REDUCE_PROGRESS_PER_SEC = 0.1 /*초당손실률1.0=100%*/

  endglobals

  struct Gatherable extends Workable

    integer biome_id = 0
    integer biome_type = 0

    timer reduce_progress_timer = null
    boolean reduce_progress_running = false
    real reduce_progress_timeout = 0./*감소타이머 작동까지 남은 시간*/

    method syncBar takes nothing returns nothing
      local real approxHp = I2R(.progress_max - .progress)
      call BlzSetUnitMaxHP(.origin_unit,.progress_max)
      if approxHp <= 1.0 then
        call SetUnitState(.origin_unit,UNIT_STATE_LIFE,1.0)
      else
        call SetUnitState(.origin_unit,UNIT_STATE_LIFE,approxHp)
      endif
    endmethod

    method stopReduceTimer takes nothing returns nothing
      call Timer.pause(.reduce_progress_timer)
      set .reduce_progress_running = false
    endmethod

    static method reduceProgressCallback takes nothing returns nothing
      local thistype this = Timer.getData(GetExpiredTimer())
      /*채집 중단 상태에서 감소*/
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
      /**/
    endmethod

    method onProgressComplete takes Unit caster returns nothing
      /*유닛죽이기(채집물 소멸)*/
      call kill()
      /*채집률 감소할 일 없어서 타이머 정지*/
      call Timer.pause(.reduce_progress_timer)
      /*채집완료 콜백 실행*/
      set EVT_GATHER_COMPLETE_UNIT = caster
      set EVT_GATHER_COMPLETE_GATHERABLE = this /*채집물 인스턴스*/
      call Event.activate(ENUM_EVENT_GATHER_COMPLETE)
    endmethod

    method onProgress takes nothing returns nothing
      set .reduce_progress_timeout = P_REDUCE_PROGRESS_TIMEOUT
      if not .reduce_progress_running then
        call startReduceTimer()
      endif
    endmethod

    static method create takes integer biomeId, integer biomeType, integer biomeLevel, real x, real y returns thistype
      local integer unitId = UDG_BIOME_GATHERABLE_ID[biomeType]
      local integer newProgress = P_HP_BASE + P_HP_PER_LEVEL * biomeLevel
			local thistype this = allocate(unitId,newProgress,x,y)
      /*바이옴id동기화*/
      set .biome_id = biomeId
      set .biome_type = biomeType
      /*무적제거(체력표시해야돼서)*/ 
      call UnitRemoveAbility(.origin_unit,'Avul')
      /*채집률 감소 타이머*/
      set .reduce_progress_timer = Timer.new(this)
      set .reduce_progress_running = false
      call startReduceTimer()
      /*일단 체력바 동기화*/
      call syncBar()
			return this
		endmethod

    method onDestroy takes nothing returns nothing
      /*타이머제거*/
      call Timer.release(.reduce_progress_timer)
    endmethod

    static method init takes nothing returns nothing

    endmethod

  endstruct

  struct GatherableSpawner

  endstruct

endlibrary
library Workable requires NPC

  globals
    private constant integer P_ACTOR_SKIN = 'SK00'
    private constant string P_ACTOR_FX1 = "Abilities/Spells/Orc/SpiritLink/SpiritLinkTarget.mdl"
    private trigger P_PROPS_CALLBACK = null
    private integer P_PROPS_INSTANCE_ID = -1
    private integer P_LAST_PROGRESS_UNIT = 0
    private real P_WORK_HPCOST = 0.05
  endglobals

  struct WorkableProps extends array

    integer progress
    integer progress_max
    boolean completed

    method requestRefresh takes nothing returns nothing
      set P_PROPS_INSTANCE_ID = this
      call TriggerEvaluate(P_PROPS_CALLBACK)
    endmethod

    method addProgress takes integer v returns nothing
      set .progress = .progress + v
      if .progress >= .progress_max then
        set .progress = .progress_max
      endif
      call requestRefresh()
    endmethod

    static method create takes integer instanceId returns thistype
      local thistype this = instanceId
      set .progress = 0
      set .progress_max = 10000
      return instanceId
    endmethod

    method destroy takes nothing returns nothing
      set .progress = 0
      set .progress_max = 0
      set .completed = false
    endmethod

  endstruct

  struct Working extends UnitActor
    
    static integer S_COLOR

    WorkableProps props
    AttatchedEffect fx

    integer progress_add = 0 /*더해질 progress양(보통은 캐스터 최대체력기반)*/

    method intervalAction takes nothing returns nothing
      /*소모할 체력 계산식*/
      local real hpAmount = .caster.getCalculatedStatValue(ENUM_STAT_MAXHP)*P_WORK_HPCOST
      /*노동력 보너스*/
      local real workPower = 1.0+((100+(.caster.getCalculatedStatValue(ENUM_STAT_RODONG)*UDG_STAT_SCALE[ENUM_STAT_RODONG]))/100)
      local real progressAdd = hpAmount * workPower
      local integer progressRemain = .props.progress_max - .props.progress
			call Effect.create("Abilities\\Weapons\\Rifle\\RifleImpact.mdl",NPC(props).x,NPC(props).y,55.,0.).setScale(3.0).kill()
      /*다른 유저의 개입으로 해당 조건을 만족할 수도 있어요*/
      if .props.progress >= .props.progress_max then
        set .want_destroy = true
      else
        call caster.setAnim("stand work lumber 1")
      endif
      /*완료조건 만족시 즉시 종료*/
      if .want_destroy then
        return
      endif
      /*체력 소모 후 프로그레스 상승*/
      if .caster.hp > hpAmount then
        /*체력소모(오버킬계산)*/
        if .props.progress + progressAdd > .props.progress_max then
          set .caster.hp = .caster.hp - (I2R(progressRemain) / workPower)
        else
          set .caster.hp = .caster.hp - hpAmount
        endif
        call .props.addProgress(R2I(progressAdd))
      else
        /*TODO 소모할 체력 부족*/
        call .props.addProgress(0)
      endif
      /*프로그레스 완료인지 한 번 더 체크해요*/
      if .props.progress >= .props.progress_max then
        set P_LAST_PROGRESS_UNIT = .caster
        set .want_destroy = true
      endif
    endmethod

    static method create takes Unit caster, WorkableProps props returns thistype
      local thistype this = allocate(caster,0,0,0,0,-1,true)
      set .props = props
      set .suspend_rclick = true
			set .suspend_stop = true
      set .interval = 0.5
      call .caster.setAnimSpeed(1.15)
      call .caster.addSkin(P_ACTOR_SKIN)
      call .caster.addColor(S_COLOR)
      call .caster.setAnim("stand work lumber 1")
      /*툰붐 생성*/
      call Effect.create("war3.w3mod:Objects/Spawnmodels/Other/ToonBoom/ToonBoom.mdl",caster.x,caster.y,caster.z,270.).kill()
      /*부착효과*/
      set .fx = AttatchedEffect.create(P_ACTOR_FX1,caster)
      return this
    endmethod

    method onDestroy takes nothing returns nothing
      call .caster.removeSkin(P_ACTOR_SKIN)
      call .caster.removeColor(S_COLOR)
      call .caster.setAnimSpeed(1.0)
      /*툰붐 생성*/
      call Effect.create("war3.w3mod:Objects/Spawnmodels/Other/ToonBoom/ToonBoom.mdl",caster.x,caster.y,caster.z,270.).kill()
      /*부착효과*/
      call .fx.kill()
    endmethod

    static method onInit takes nothing returns nothing
      set S_COLOR = BlzConvertColorRGBA(204,153,102,192)
    endmethod

  endstruct

  struct Workable extends NPC

    delegate WorkableProps props

    stub method onProgressStart takes Unit caster returns nothing

    endmethod

    method onInteract takes Unit caster returns nothing
      if .progress < .progress_max then
        call Working.create(caster,this)
        call onProgressStart(caster)
      else
        /**/
      endif
		endmethod

    stub method syncBar takes nothing returns nothing
      
    endmethod

    stub method onProgress takes nothing returns nothing

    endmethod

    stub method onProgressComplete takes Unit caster returns nothing
      
    endmethod

    /**/
    stub method propRefresh takes nothing returns nothing
      /*진척도 표시*/
      call onProgress()
      /*완료 시*/
      if .progress >= .progress_max and not .completed then
        call onProgressComplete(P_LAST_PROGRESS_UNIT)
        set .completed = true
      endif
      /*체력바 동기화*/
      call syncBar()
    endmethod

		static method create takes integer unitId, integer progressMax, real x, real y returns thistype
			local thistype this = allocate(unitId,x,y,1.25)
      /*props초기화*/
      set .props = WorkableProps.create(this)
      set .progress_max = progressMax
			return this
		endmethod

    method onDestroy takes nothing returns nothing
      call .props.destroy()
    endmethod

    /*PROPS 변경 시 콜백*/
    static method propsCallback takes nothing returns nothing
      local thistype this = P_PROPS_INSTANCE_ID
      if P_PROPS_INSTANCE_ID <= 0 then
        return
      endif
      call propRefresh()
    endmethod
    
    private static method onInit takes nothing returns nothing
      /*PROPS 변경 시 콜백*/
      set P_PROPS_CALLBACK = CreateTrigger()
      call TriggerAddCondition(P_PROPS_CALLBACK,function thistype.propsCallback)
    endmethod 

  endstruct

endlibrary
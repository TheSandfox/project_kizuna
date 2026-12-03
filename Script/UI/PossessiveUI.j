library PossessiveUI requires UI

  globals
    private hashtable P_HASH = InitHashtable()
    private trigger P_ACTOR_DESTROY_CALLBACK = null
    private integer P_ACTOR_DESTROY_INSTANCE = -1
  endglobals

  struct UIPossess extends UnitActor

    integer ui_type_id

    static method create takes Unit caster, integer uiTypeId returns thistype
      local thistype this = allocate(caster,0,0.,0.,0,-1,true)
      set .ui_type_id = uiTypeId
      call SaveInteger(P_HASH,uiTypeId,0,this)
      return this
    endmethod

    method onDestroy takes nothing returns nothing
      call .caster.issueImmediateOrder("stop")
      set P_ACTOR_DESTROY_INSTANCE = this
      call TriggerEvaluate(P_ACTOR_DESTROY_CALLBACK)
    endmethod

  endstruct

  struct PossessiveUI extends UI

    /*각 UI별 조건*/
    stub method openFilter takes Unit caster returns boolean
      return true
    endmethod

    /*필수조건*/
    method openFilterRaw takes Unit caster returns boolean
      /*유효하지 않은 캐스터*/
      if caster <= 0 then
        return false
      endif
      /*레이어검사*/
      if .input_layer != -1 and User.getCurrentInputLayer(caster.owner) > .input_layer then
        return false
      endif
      /*부활가능한 유닛만 열 수 있음*/
      if not caster.is_revive then
        return false
      endif
      return openFilter(caster)
    endmethod

    method openRequest takes Unit caster returns nothing
      /*등록된 액터 확인*/
      if LoadInteger(P_HASH,.ui_type_id,0) > 0 then
        return
      endif
      /*추가조건 검사*/
      if not openFilterRaw(caster) then
        return
      endif
      /*가시성처리*/
      call visibleForPlayer(true)
      /*얼리기 액터 생성*/
      if .visible_flag then
        call UIPossess.create(caster,.ui_type_id)
      endif
    endmethod

    method getPossessActor takes nothing returns UIPossess
      return UIPossess(LoadInteger(P_HASH,.ui_type_id,0))
    endmethod

    stub method onVisible takes boolean flag returns nothing
      local integer actorId = 0
      if flag then
        return
      endif
      set actorId = LoadInteger(P_HASH,.ui_type_id,0)
      if actorId > 0 then
        call RemoveSavedInteger(P_HASH,.ui_type_id,0)
        call UIPossess(actorId).destroy()
      endif
    endmethod

    private static method actorDestroyCallback takes nothing returns nothing
      local UIPossess actor = UIPossess(P_ACTOR_DESTROY_INSTANCE)
      local integer uiId = 0
      if actor <= 0 then
        return
      endif
      if LoadInteger(P_HASH,actor.ui_type_id,0) != actor then
        return
      endif
      call RemoveSavedInteger(P_HASH,actor.ui_type_id,0)
      set uiId = UI.getByPlayerRaw(actor.caster.owner,actor.ui_type_id)
      if uiId > 0 then
        call UI(uiId).visibleForPlayer(false)
      endif
    endmethod

    private static method onInit takes nothing returns nothing
      set P_ACTOR_DESTROY_CALLBACK = CreateTrigger()
      call TriggerAddCondition(P_ACTOR_DESTROY_CALLBACK,function thistype.actorDestroyCallback)
    endmethod

  endstruct

endlibrary
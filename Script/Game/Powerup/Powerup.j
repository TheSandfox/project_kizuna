//! import "Dressup.j"
//! import "AbilityTable.j"

library Powerup initializer init requires Object, Ability, User, Table

  globals
    private integer array P_RANDOM_STAT
    private integer P_RANDOM_STAT_SIZE = 0
    private string P_FX_LEVELUP = "war3.w3mod:Abilities/Spells/Other/Levelup/LevelupCaster.mdl"

    private integer P_ABILITY_LEVEL_3 = 3
  endglobals

  /*최대로 동시에 플레이어 수*출력할 파워업아이템개수 만큼 존재할 수 있다.*/
  struct PowerupItem extends array
    private integer type
    private integer value

    method setEmpty takes nothing returns nothing
      set .type = -1
      set .value = -1
    endmethod

    method setType takes integer newType returns nothing
      set .type = newType
    endmethod

    method setValue takes integer newValue returns nothing
      set .value = newValue
    endmethod

    method setTypeValue takes integer newType, integer newValue returns nothing
      set .type = newType
      set .value = newValue
    endmethod

    method getType takes nothing returns integer
      return .type
    endmethod

    method getValue takes nothing returns integer
      return .value
    endmethod

    method isEmpty takes nothing returns boolean
      return .type < 0
    endmethod

    /*어빌리티 가르치기*/
    method applyAbility takes Unit target, integer abilityId returns boolean
      local Ability newAbility = 0
      set newAbility = Ability.addUnitAbility(target,abilityId)
      if newAbility < 0 then
        /*공간없어서실패(음수값=자리없음)*/
        return false
      else
        /*무기안꼈으면 장착시켜주기*/
        if target.getWeaponAbility() <= 0 and Ability.getTypeCastType(newAbility.id) == ENUM_CAST_TYPE_WEAPON then
          call Ability.setUnitWeaponAbility(target,newAbility)
        endif
        return true
      endif
    endmethod

    /*드레스업 적용하기(어빌리티를 배울 수 있어야함)*/
    method applyDressup takes Unit target, integer skinId returns boolean
      local Ability newAbility = Ability.addUnitAbility(target,UnitData.getInteger(skinId,ENUM_UNIT_PARAM_INITIAL_ABILITY))
      if newAbility < 0 then
        /*공간없어서실패(음수값=자리없음)*/
        return false
      else
        /*무기안꼈으면 장착시켜주기*/
        if target.getWeaponAbility() <= 0 and Ability.getTypeCastType(newAbility.id) == ENUM_CAST_TYPE_WEAPON then
          call Ability.setUnitWeaponAbility(target,newAbility)
        endif
        /*실제로 스킨 바꿔주기*/
        call Dressup(target).change(skinId)
        return true
      endif
    endmethod

    /*치트적용*/
    method applyCheat takes Unit target, integer flag returns boolean
      if flag == 0 then
        call DoNothing()
      else
        call target.plusStatValue(ENUM_STAT_ATTACK,50)
        call target.plusStatValue(ENUM_STAT_MAGICPOWER,50)
        call target.plusStatValue(ENUM_STAT_RODONG,50)
        call target.plusStatValue(ENUM_STAT_INSIGHT,100)
        call target.plusStatValue(ENUM_STAT_MOVEMENT_SPEED,75)
        call target.plusStatValue(ENUM_STAT_ATTACK_SPEED,0.5)
        call target.multiplyStatValue(ENUM_STAT_ATTACK,1.0)
        call target.multiplyStatValue(ENUM_STAT_DEFENSE,1.0)
        call target.multiplyStatValue(ENUM_STAT_MAGICPOWER,1.0)
        call target.multiplyStatValue(ENUM_STAT_MAXHP,1.0)
        call target.multiplyStatValue(ENUM_STAT_HPREGEN,1.0)
        call target.multiplyStatValue(ENUM_STAT_MAXMP,1.0)
        call target.multiplyStatValue(ENUM_STAT_MPREGEN,1.0)
        call target.multiplyStatValue(ENUM_STAT_RODONG,1.0)
        call target.multiplyStatValue(ENUM_STAT_INSIGHT,1.0)
      endif
      return true
    endmethod

    /*유닛에게 파워업 적용하기*/
    method apply takes Unit target returns boolean
      local boolean result = false
      if isEmpty() or target <= 0 then
        return false
      endif
      /*TODO 파워업아이템 유형에 따라 실행*/
      /*TODO 어빌리티 배우기*/
      if .type == ENUM_POWERUP_ITEM_TYPE_ABILITY then
        set result = applyAbility(target,.value)
        /*TODO 스탯증가*/
      elseif .type == ENUM_POWERUP_ITEM_TYPE_STAT then
        call target.plusStatValue(.value,CONFIG_POWERUP_STAT_AMOUNT*UDG_STAT_NORMAL_VALUE[.value])
        return true
      /*TODO 드레스업, 어빌리티 습득을 동반하기 때문에 유사하게 체크*/
      elseif .type == ENUM_POWERUP_ITEM_TYPE_DRESSUP then
        set result = applyDressup(target,.value)
      elseif .type == ENUM_POWERUP_ITEM_TYPE_CHEAT then
        set result = applyCheat(target,.value)
      endif
      /* 파워업 성공 시 이펙트출력 */
      if result then
        call Effect.create(UDG_POWERUP_ITEM_TYPE_FX[.type],target.x,target.y,target.z,270.).setDuration(2.0)
      else /*실패 시 에러*/

      endif
      return result
    endmethod

  endstruct

  /*매우 많이 존재할 수 있다.(extends array 사용 x)*/
  struct Powerup
    private static trigger P_CALLBACK
    
    integer type = -1
    integer value = 0 /*캐릭터 몇 레벨 달성 증강인지, 채집된 채집물 id, 토벌된 보스 id 등..*/

    static method create takes integer ptype, integer newVal returns thistype
      local thistype this = allocate()
      set .type = ptype
      set .value = newVal
      return this
    endmethod

    static method onInit takes nothing returns nothing
      set P_CALLBACK = CreateTrigger()
    endmethod

  endstruct

  /*플레이어 수 만큼 존재할 수 있다.*/
  struct PowerupManager extends array

    player owner
    delegate Array powerup_list
    Array random_stat_list

    method getPowerupItem takes integer index returns PowerupItem
      return PowerupItem(CONFIG_POWERUP_ITEM_MAX*GetPlayerId(owner)+index)
    endmethod

    /*레벨업*/
    method extractLevel takes integer level returns nothing
      local integer i = 0
      local Unit target = User.getFocusUnit(.owner)
      local integer skinId = Dressup(target).currentSkin
      local integer abilityTypeId = UnitData.getInteger(skinId,ENUM_UNIT_PARAM_ABILITY_LEVEL_3)
      /*어빌리티보상*/
      if target > 0 and skinId > 0 and abilityTypeId > 0then
        if level ==  P_ABILITY_LEVEL_3 then
          /*3렙달성보상*/
          call getPowerupItem(0).setTypeValue(ENUM_POWERUP_ITEM_TYPE_ABILITY,abilityTypeId)
          call getPowerupItem(1).setTypeValue(ENUM_POWERUP_ITEM_TYPE_ABILITY,abilityTypeId)
          call getPowerupItem(2).setTypeValue(ENUM_POWERUP_ITEM_TYPE_ABILITY,abilityTypeId)
          call getPowerupItem(3).setTypeValue(ENUM_POWERUP_ITEM_TYPE_ABILITY,abilityTypeId)
          call getPowerupItem(4).setTypeValue(ENUM_POWERUP_ITEM_TYPE_ABILITY,abilityTypeId)
          return
        endif
      endif
      /*(특정 조건 해당 안되면)그냥스탯*/
      call .random_stat_list.shuffle()
      loop
        exitwhen i >= CONFIG_POWERUP_ITEM_MAX
        call getPowerupItem(i).setType(ENUM_POWERUP_ITEM_TYPE_STAT)
        call getPowerupItem(i).setValue(.random_stat_list.getValue(i))
        set i = i + 1
      endloop
    endmethod

    /*드레스업==캐릭터선택*/
    method extractDressup takes nothing returns nothing
      call getPowerupItem(0).setTypeValue(ENUM_POWERUP_ITEM_TYPE_DRESSUP,'HR00')
      call getPowerupItem(1).setTypeValue(ENUM_POWERUP_ITEM_TYPE_DRESSUP,'HR01')
      call getPowerupItem(2).setTypeValue(ENUM_POWERUP_ITEM_TYPE_DRESSUP,'HR05')
      call getPowerupItem(3).setTypeValue(ENUM_POWERUP_ITEM_TYPE_DRESSUP,'HR06')
      call getPowerupItem(4).setTypeValue(ENUM_POWERUP_ITEM_TYPE_DRESSUP,'HR08')
    endmethod

    /*치트*/
    method extractCheat takes nothing returns nothing
      call getPowerupItem(0).setTypeValue(ENUM_POWERUP_ITEM_TYPE_CHEAT,1)
      call getPowerupItem(1).setTypeValue(ENUM_POWERUP_ITEM_TYPE_CHEAT,0)
      call getPowerupItem(2).setEmpty()
      call getPowerupItem(3).setEmpty()
      call getPowerupItem(4).setEmpty()
    endmethod

    method extract takes nothing returns nothing
      local Powerup currentPowerup = Powerup(getValue(0))
      if currentPowerup > 0 then
        /*Extract*/
        if currentPowerup.type == ENUM_POWERUP_TYPE_LEVEL or /*
          */currentPowerup.type == ENUM_POWERUP_TYPE_GATHER_LUMBER or /*
          */currentPowerup.type == ENUM_POWERUP_TYPE_GATHER_ORE or /*
          */currentPowerup.type == ENUM_POWERUP_TYPE_BOSS or /*
          */currentPowerup.type == ENUM_POWERUP_TYPE_LANDMARK /*
        */then
          call extractLevel(currentPowerup.value)
        // elseif currentPowerup.type == ENUM_POWERUP_TYPE_GATHER_LUMBER then
        // elseif currentPowerup.type == ENUM_POWERUP_TYPE_GATHER_ORE then
        // elseif currentPowerup.type == ENUM_POWERUP_TYPE_BOSS then
        // elseif currentPowerup.type == ENUM_POWERUP_TYPE_LANDMARK then
        /*드레스업 Extract*/
        elseif currentPowerup.type == ENUM_POWERUP_TYPE_DRESSUP then
          call extractDressup()
          /*테스트버전용*/
        elseif currentPowerup.type == ENUM_POWERUP_TYPE_CHEAT then
          call extractCheat()
        endif
      endif
    endmethod

    /*파워업 추가하기*/
    method addPowerup takes Powerup pw returns nothing
      local Unit focusUnit = User.getFocusUnit(.owner)
      call add(pw)
      /*없었다가 생기면 바로 추출&유동텍스트 출력*/
      if .size == 1 then
        /*추출*/
        call extract()
        /*유동텍스트*/
        set InstantText.SIZE = 20.
        set InstantText.R = 255
        set InstantText.G = 192
        set InstantText.B = 192
        call InstantText.createForPlayer(focusUnit.x,focusUnit.y,75,"파워업 획득!",.owner)
      endif
      /*레벨업 보상이면 이펙트 출력*/
      if pw.type == ENUM_POWERUP_TYPE_LEVEL then
        call Effect.createAttatched(P_FX_LEVELUP,focusUnit.origin_unit,"origin").setDuration(2.0)
      endif
      set EVT_POWERUP_ADD_PLAYER = .owner
      set EVT_POWERUP_ADD_UNIT = focusUnit
      call Event.activate(ENUM_EVENT_POWERUP_ADD)
    endmethod

    /*첫 칸의 파워업 제거하고 땡겨오기*/
    method removePowerup takes nothing returns nothing
      local Powerup pu = Powerup(getValue(0))
      if .size > 0 and pu > 0 then
        call pu.destroy()
        call remove(0)
        set pu = Powerup(getValue(0))
        if pu > 0 then
          call extract()
        endif
      endif
    endmethod

    method applyPowerupItem takes Unit target, integer slot returns nothing
      local boolean result = false
      local PowerupItem pitem = getPowerupItem(slot)
      local integer i = 0
      /*해당 슬롯에 파워업아이템이 없음*/
      if pitem.isEmpty() then
        return
      endif
      /*선택한 파워업아이템을 적용*/
      set result = pitem.apply(target)
      if not result then
        /*TODO SEND ERROR*/
        /*작성필요*/
        return
      endif
      /*파워업아이템 슬롯 비우기*/
      loop 
        exitwhen i >= CONFIG_POWERUP_ITEM_MAX
        call getPowerupItem(i).setEmpty()
        set i = i + 1
      endloop
      /*현재파워업을 제거*/
      call removePowerup()
      /*적용 성공 시*/
      if result then
        set EVT_POWERUP_PLAYER = .owner
        set EVT_POWERUP_UNIT = target
        call Event.activate(ENUM_EVENT_POWERUP)
        if GetLocalPlayer() == .owner then
          call PlaySoundBJ(gg_snd_BigButtonClick)
        endif
      endif
      /*UIREFRESH*/
      set EVT_UI_REFRESH_ABILITY = -1
      set EVT_UI_REFRESH_PLAYER = .owner
      set EVT_UI_REFRESH_SLOT = -1
      call Event.activate(ENUM_EVENT_ABILITY_UI_REFRESH)
    endmethod

    method isEmpty takes nothing returns boolean
      return .size <= 0
    endmethod

    static method giveCheat takes nothing returns nothing
      local Array arr = Timer.getData(GetExpiredTimer())
      call thistype(arr.getValue(0)).addPowerup(Powerup.create(arr.getValue(1),arr.getValue(2)))
      call arr.destroy()
      call Timer.release(GetExpiredTimer())
    endmethod

    static method create takes player owner returns thistype
      local integer i = 0
      local thistype this = GetPlayerId(owner)
      local Array arr = Array.create()
      local timer t = Timer.new(arr)
      set .owner = owner
      /*파워업 배열 초기화*/
      set .powerup_list = Array.create()
      /*랜덤스탯 배열 초기화(스탯증강 능력치 선택할 때 필요함)*/
      set .random_stat_list = Array.create()
      loop
        exitwhen i >= P_RANDOM_STAT_SIZE
        call .random_stat_list.add(P_RANDOM_STAT[i])
        set i = i + 1
      endloop
      /*파워업아이템들 빈값으로 초기화*/
      set i = 0
      loop
        exitwhen i >= CONFIG_POWERUP_ITEM_MAX
        call getPowerupItem(i).setEmpty()
        set i = i + 1
      endloop
      /*테스트버전*/
      call arr.add(this)
      call arr.add(ENUM_POWERUP_TYPE_CHEAT)
      call arr.add(0)
      call Timer.start(t,0.5,false,function thistype.giveCheat)
      /**/
      set t = null
      return this
    endmethod

    /*레벨업 콜백*/
    static method levelCallback takes nothing returns nothing
      local Unit u = Unit(EVT_LEVEL_UNIT)
      local integer diff = EVT_LEVEL_LEVEL_DIFF
      local thistype this = 0
      local integer i = 0
      if GetPlayerId(u.owner) < CONFIG_PLAYER_MAX and diff > 0 then
        set this = GetPlayerId(u.owner)
        /*상승한 레벨만큼 파워업 추가*/
        loop
          exitwhen i >= diff
          call addPowerup(Powerup.create(ENUM_POWERUP_TYPE_LEVEL,u.level-diff+i+1))
          set i = i + 1
        endloop
      endif
    endmethod

    private static method onInit takes nothing returns nothing
      local trigger t = null
      /*유닛 레벨업 시*/
      set t = CreateTrigger()
      call Event.register(t,ENUM_EVENT_LEVEL)
      call TriggerAddCondition(t,function thistype.levelCallback)
      set t = null
    endmethod

  endstruct

  /*랜덤스탯으로 줄거 초기화*/
  private function init takes nothing returns nothing
    set P_RANDOM_STAT_SIZE = 0
    /**/
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_MAXHP
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_HPREGEN
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_MAXMP
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_MPREGEN
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_ATTACK
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_DEFENSE
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_ARMOR_PENET
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_MAGICPOWER
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    /*마법공격을 하는 적이 없어서 제외했어요*/
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_RESISTANCE
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_MAGIC_PENET
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_ACCURACY
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_EVASION
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_SPELL_BOOST
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_LUCK
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_RODONG
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_INSIGHT
    set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_LOVE
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
    // set P_RANDOM_STAT[P_RANDOM_STAT_SIZE] = ENUM_STAT_GREED
    // set P_RANDOM_STAT_SIZE = P_RANDOM_STAT_SIZE + 1
  endfunction

endlibrary

//! import "PowerupUI.j"
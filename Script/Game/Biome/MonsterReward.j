library MonsterReward requires Monster, Boss

  globals
    private constant string P_FX_PATH_EXP = "Units/Human/HeroBloodElf/BloodElfBall.mdl"
    private constant string P_FX_PATH_EXP_LUCKY = "Abilities/Weapons/FaerieDragonMissile/FaerieDragonMissile.mdl"
  endglobals

  struct MonsterRewardMissile extends Missile

    Unit buffredTarget = 0
    AttatchedEffect afx = 0
    real reward_scale = 1.0

    method onBound takes nothing returns nothing
      local real dist = 0.
      call setTarget(.buffredTarget)
      set dist = Math.distancePoints(.x,.y,.target.x,.target.y)
      /*바운스관련 속성 제거*/
      set .z_velo = 0.
      set .gravity = 0.
      /*커브*/
			set .curve = CurveBezier2.create(.x,.y,0.,.target.x,.target.y,0.)
			set .curve.overtime = GetRandomReal(0.5,0.75)/*일단하드코딩*/
			call CurveBezier2(.curve).setX(0,.x)
			call CurveBezier2(.curve).setY(0,.y)
			call CurveBezier2(.curve).setZ(0,0.)
			call CurveBezier2(.curve).setX(1,.target.x)
			call CurveBezier2(.curve).setY(1,.target.y)
			call CurveBezier2(.curve).setZ(1,0.)
			call CurveBezier2(.curve).setProjectedControlPoint(0,0.5*dist,300+GetRandomReal(0.25,0.5)*dist,GetRandomReal(30,150))
    endmethod

		static method create takes Unit owner, string fxPath, real x, real y, real z, real rewardScale, Unit target returns thistype
			local thistype this = allocate(owner,fxPath,x,y,z,GetRandomReal(0.0,360.0))
      /*튕기기 파라미터*/
      set .velo = GetRandomReal(50,150)
      set .z_velo = 1500.+GetRandomReal(-100.0,100.0)
      set .gravity = .z_velo * (3.5+GetRandomReal(-0.25,0.25))
      /*튕기는 시점에 설정해줄 타겟*/
      set .buffredTarget = target
      /*보상량 배율*/
      set .reward_scale = rewardScale
			return this
		endmethod

		method onDestroy takes nothing returns nothing
      if .afx > 0 then
        call .afx.kill()
      endif
      set .afx = 0
		endmethod

	endstruct

  /*경험치보상*/
  struct MonsterRewardExpMissile extends MonsterRewardMissile

    boolean isLucky = false

    stub method executeTarget takes Unit target returns nothing
      local real expValue = 8.+I2R(.owner.level*2)
      if .isLucky then
        set InstantText.SIZE = 8
        call InstantText.createForPlayer(target.x+GetRandomReal(-32,32),target.y+GetRandomReal(-32,32),target.z,UDG_STAT_COLOR[ENUM_STAT_LUCK]+"x2|r",target.owner)
        call target.addExp(expValue*2)
      else
        call target.addExp(expValue)
      endif
    endmethod

    static method create takes Unit owner, real x, real y, real z, real rewardScale, Unit target returns thistype
      local thistype this = allocate(owner, P_FX_PATH_EXP, x, y, z, rewardScale, target)
      set .isLucky = target.luckyTest(target.getCalculatedStatValue(ENUM_STAT_LUCK),0.10,100)
      if .isLucky then
        set .afx = AttatchedEffect.create(P_FX_PATH_EXP_LUCKY,this)
      endif
      return this
    endmethod

  endstruct

  struct MonsterRewardExpMissileSpawner extends UnitActor
    
    private static string S_FX = "Objects/Spawnmodels/Undead/UDeathSmall/UDeathSmall.mdl" 

    integer count

    method intervalAction takes nothing returns nothing
      local Missile ms = 0
      local real rx = .caster.x+GetRandomReal(-64,64)
      local real ry = .caster.y+GetRandomReal(-64,64)
      set .count = .count - 1
      set ms = MonsterRewardExpMissile.create(.caster,rx,ry,.caster.z,1.0,.target)
      /*튕기기 파라미터*/
      set ms.velo = GetRandomReal(50,800)
      set ms.z_velo = 1500.+GetRandomReal(-100.0,1000.0)
      set ms.gravity = ms.z_velo * (2.5+GetRandomReal(-0.25,0.25))
      call Effect.create(S_FX,rx,ry,GetRandomReal(0,75),270.).setScale(0.75).setDuration(4.0)
      /**/
      if .count <= 0 then
        set .want_destroy = true
      endif
    endmethod

    static method create takes Unit caster, Unit target, integer count returns thistype
      local thistype this = allocate(caster,target,0,0,0,-1,false)
      call suspendFree()
      set .count = count
      set .interval = 0.1
      return this
    endmethod

  endstruct

  struct MonsterReward extends array

    /*특정 몬스터가 사망함*/
    static method deathCallback takes nothing returns nothing
      local Unit deadUnit = EVT_DEATH_UNIT
      local Unit killer = EVT_DEATH_KILLER
      local Unit focusUnit = 0
      local integer i = 0
      local Array units = 0
      if (deadUnit <=0) or (deadUnit.class != UDG_UNIT_CLASS_NAME[ENUM_UNIT_CLASS_MONSTER] and deadUnit.class != UDG_UNIT_CLASS_NAME[ENUM_UNIT_CLASS_BOSS]) then
        return
      endif
      if (killer <= 0 or deadUnit.class == UDG_UNIT_CLASS_NAME[ENUM_UNIT_CLASS_BOSS]) then
        /*여러 플레이어에게 나눠주는 액션*/
        set units = Array.create()
        /*접속중인 플레이어 세기*/
        loop
          exitwhen i >= CONFIG_PLAYER_MAX
          set focusUnit = User.getFocusUnit(Player(i))
          if focusUnit > 0 then
            call units.add(focusUnit)
          endif
          set i = i + 1
        endloop
        /*보상뿌리기*/
        set i = 0
        loop
          exitwhen i >= units.size
          if deadUnit.class == UDG_UNIT_CLASS_NAME[ENUM_UNIT_CLASS_BOSS] then
            call MonsterRewardExpMissileSpawner.create(deadUnit,Unit(units.getValue(i)),20)
          else
            /*지역재건몰살경험치*/
            call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0/I2R(units.size),Unit(units.getValue(i)))
            call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0/I2R(units.size),Unit(units.getValue(i)))
            call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0/I2R(units.size),Unit(units.getValue(i)))
            call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0/I2R(units.size),Unit(units.getValue(i)))
            call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0/I2R(units.size),Unit(units.getValue(i)))
          endif
          set i = i + 1
        endloop
        call units.destroy()
      else
        /*막타쳐서 죽이는 등 한명에게 몰빵하는 액션*/
        call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0,killer)
        call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0,killer)
        call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0,killer)
        call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0,killer)
        call MonsterRewardExpMissile.create(deadUnit,deadUnit.x,deadUnit.y,deadUnit.z,1.0,killer)
      endif
    endmethod

    static method init takes nothing returns nothing
      local trigger t = null
      /*임의의 유닛이 사망함*/
      set t = CreateTrigger()
      call Event.register(t,ENUM_EVENT_DEATH)
      call TriggerAddCondition(t,function thistype.deathCallback)
      /**/
      set t = null
    endmethod

  endstruct

endlibrary
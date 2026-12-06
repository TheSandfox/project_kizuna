globals
    constant integer ENUM_BUFF_PARAM_ID = 0
    constant integer ENUM_BUFF_PARAM_NAME = 1
    constant integer ENUM_BUFF_PARAM_ICON_PATH = 2
    constant integer ENUM_BUFF_PARAM_INDIVISUAL = 3
    constant integer ENUM_BUFF_PARAM_POSITIVE = 4
    constant integer ENUM_BUFF_PARAM_DISPLAY = 5
    constant integer ENUM_BUFF_PARAM_CAST = 6
    constant integer ENUM_BUFF_PARAM_DELAY = 7
    constant integer ENUM_BUFF_PARAM_DURATION = 8
    constant integer ENUM_BUFF_PARAM_RANGE = 9
    constant integer ENUM_BUFF_PARAM_RANGE_SECONDARY = 10
    constant integer ENUM_BUFF_PARAM_BACKSWING = 11
    constant integer ENUM_BUFF_PARAM_RADIUS_1 = 12
    constant integer ENUM_BUFF_PARAM_RADIUS_2 = 13
    constant integer ENUM_BUFF_PARAM_RADIUS_3 = 14
    constant integer ENUM_BUFF_PARAM_ROTSPEED = 15
    constant integer ENUM_BUFF_PARAM_STARTAT = 16
    constant integer ENUM_BUFF_PARAM_VELO = 17
    constant integer ENUM_BUFF_PARAM_INTERVAL = 18
    constant integer ENUM_BUFF_PARAM_WIDTH = 19
    constant integer ENUM_BUFF_PARAM_CHARGE = 20
    constant integer ENUM_BUFF_PARAM_COUNT = 21
    constant integer ENUM_BUFF_PARAM_TARGET_MAX = 22
    constant integer ENUM_BUFF_PARAM_CHARGE_DURATION = 23
    constant integer ENUM_BUFF_PARAM_CHARGE_SPEED = 24
    constant integer ENUM_BUFF_PARAM_KNOCKBACK_DISTANCE = 25
    constant integer ENUM_BUFF_PARAM_KNOCKBACK_DURATION = 26
    constant integer ENUM_BUFF_PARAM_DAMAGE_BASE = 27
    constant integer ENUM_BUFF_PARAM_DAMAGE_PRIMARY = 28
    constant integer ENUM_BUFF_PARAM_DAMAGE_SECONDARY = 29
    constant integer ENUM_BUFF_PARAM_DAMAGE_PER_LEVEL = 30
    constant integer ENUM_BUFF_PARAM_DAMAGE_AMPLIFIER_1 = 31
    constant integer ENUM_BUFF_PARAM_DAMAGE_AMPLIFIER_2 = 32
    constant integer ENUM_BUFF_PARAM_DAMAGE_AMPLIFIER_3 = 33
    constant integer ENUM_BUFF_PARAM_DAMAGE_AMPLIFIER_4 = 34
    constant integer ENUM_BUFF_PARAM_DAMAGE_STAT_1 = 35
    constant integer ENUM_BUFF_PARAM_DAMAGE_STAT_2 = 36
    constant integer ENUM_BUFF_PARAM_DAMAGE_STAT_3 = 37
    constant integer ENUM_BUFF_PARAM_DAMAGE_STAT_4 = 38
    constant integer ENUM_BUFF_PARAM_DAMAGE_ID_1 = 39
    constant integer ENUM_BUFF_PARAM_DAMAGE_ID_2 = 40
    constant integer ENUM_BUFF_PARAM_DAMAGE_ID_3 = 41
    constant integer ENUM_BUFF_PARAM_DAMAGE_ID_4 = 42
    constant integer ENUM_BUFF_PARAM_DATA_REAL_1 = 43
    constant integer ENUM_BUFF_PARAM_DATA_REAL_2 = 45
    constant integer ENUM_BUFF_PARAM_DATA_REAL_3 = 47
    constant integer ENUM_BUFF_PARAM_DATA_REAL_4 = 49
    constant integer ENUM_BUFF_PARAM_DATA_REAL_5 = 51
    constant integer ENUM_BUFF_PARAM_DATA_INTEGER_1 = 53
    constant integer ENUM_BUFF_PARAM_DATA_INTEGER_2 = 55
    constant integer ENUM_BUFF_PARAM_DATA_INTEGER_3 = 57
    constant integer ENUM_BUFF_PARAM_DATA_INTEGER_4 = 59
    constant integer ENUM_BUFF_PARAM_DATA_INTEGER_5 = 61
    constant integer ENUM_BUFF_PARAM_DATA_BOOLEAN_1 = 63
    constant integer ENUM_BUFF_PARAM_DATA_BOOLEAN_2 = 65
    constant integer ENUM_BUFF_PARAM_DATA_BOOLEAN_3 = 67
    constant integer ENUM_BUFF_PARAM_DATA_BOOLEAN_4 = 69
    constant integer ENUM_BUFF_PARAM_DATA_BOOLEAN_5 = 71
endglobals

//! textmacro buffParam10d0
globals
	public constant integer ID = '10d0'
	public constant string NAME = "사기의 외침"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_Shout1.blp"
	public constant integer INDIVISUAL = 2
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.06
	public constant real DAMAGE_AMPLIFIER_1 = 0.5
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_HPREGEN
	public constant integer DAMAGE_STAT_2 = ENUM_STAT_ATTACK
	public constant real DATA_REAL_1 = 0.15
	public constant real DATA_REAL_2 = 0.01
endglobals
//! endtextmacro

//! textmacro buffParam10g0
globals
	public constant integer ID = '10g0'
	public constant string NAME = "그물 던지기"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNEnsnare.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.06
	public constant real DAMAGE_AMPLIFIER_1 = 0.2
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ACCURACY
	public constant real DATA_REAL_1 = 0.33
endglobals
//! endtextmacro

//! textmacro buffParam10v0
globals
	public constant integer ID = '10v0'
	public constant string NAME = "끈적 거미"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_MonsterSpiderCarapace_01.blp"
	public constant integer INDIVISUAL = 1
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.06
	public constant real DAMAGE_AMPLIFIER_1 = 0.03
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ATTACK
	public constant real DATA_REAL_1 = 5.0
endglobals
//! endtextmacro

//! textmacro buffParam10y0
globals
	public constant integer ID = '10y0'
	public constant string NAME = "오염된 식칼"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_storm_ui_icon_stitches_slam.blp"
	public constant integer INDIVISUAL = 1
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.06
	public constant real DAMAGE_AMPLIFIER_1 = 0.025
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_MAXHP
endglobals
//! endtextmacro

//! textmacro buffParam10z0
globals
	public constant integer ID = '10z0'
	public constant string NAME = "맑은 물"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_Water0.blp"
	public constant integer INDIVISUAL = 2
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_BASE = 20.0
	public constant real DAMAGE_PER_LEVEL = 0.06
	public constant integer DATA_INTEGER_1 = 50
endglobals
//! endtextmacro

//! textmacro buffParam10A0
globals
	public constant integer ID = '10A0'
	public constant string NAME = "빵"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_Pan0.blp"
	public constant integer INDIVISUAL = 2
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_BASE = 50.0
	public constant real DAMAGE_PER_LEVEL = 0.06
	public constant integer DATA_INTEGER_1 = 50
endglobals
//! endtextmacro

//! textmacro buffParam2000
globals
	public constant integer ID = '2000'
	public constant string NAME = "전투자극제"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_terran-stimpack-color.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.175
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ATTACK
	public constant real DATA_REAL_1 = 0.3
	public constant real DATA_REAL_2 = 0.1
endglobals
//! endtextmacro

//! textmacro buffParam2070
globals
	public constant integer ID = '2070'
	public constant string NAME = "불붙은 시미터"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_Gangplank_Passive.blp"
	public constant integer INDIVISUAL = 1
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real INTERVAL = 0.5
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.85
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_HPREGEN
	public constant integer DAMAGE_ID_1 = '2071'
	public constant real DATA_REAL_1 = 1.0
endglobals
//! endtextmacro

//! textmacro buffParam20b0
globals
	public constant integer ID = '20b0'
	public constant string NAME = "퇴마의 장막"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNSpellBreakerMagicDefend.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 1.65
	public constant real DAMAGE_AMPLIFIER_2 = 0.45
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ATTACK
	public constant real DATA_REAL_1 = 0.2
endglobals
//! endtextmacro

//! textmacro buffParam20c0
globals
	public constant integer ID = '20c0'
	public constant string NAME = "맹독 칼날"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNEnvenomedSpear.blp"
	public constant integer INDIVISUAL = 1
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real INTERVAL = 0.5
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.2
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ACCURACY
	public constant integer DAMAGE_ID_1 = '20c1'
endglobals
//! endtextmacro

//! textmacro buffParam20d0
globals
	public constant integer ID = '20d0'
	public constant string NAME = "회심의 일격(감속)"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_Paladin_SwiftRetribution.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real DURATION = 5.0
endglobals
//! endtextmacro

//! textmacro buffParam20d1
globals
	public constant integer ID = '20d1'
	public constant string NAME = "회심의 일격(추뎀)"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_Paladin_SwiftRetribution.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 1.25
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ACCURACY
endglobals
//! endtextmacro

//! textmacro buffParam20g0
globals
	public constant integer ID = '20g0'
	public constant string NAME = "광폭화"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNBerserkForTrolls.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.15
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ATTACK
	public constant real DATA_REAL_1 = 0.5
endglobals
//! endtextmacro

//! textmacro buffParam20h0
globals
	public constant integer ID = '20h0'
	public constant string NAME = "자연의 결속(캐스터)"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNManaFlare.blp"
	public constant integer INDIVISUAL = 2
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
endglobals
//! endtextmacro

//! textmacro buffParam20h1
globals
	public constant integer ID = '20h1'
	public constant string NAME = "자연의 결속(타겟)"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNManaFlare.blp"
	public constant integer INDIVISUAL = 2
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.027
	public constant real DAMAGE_AMPLIFIER_2 = 0.022
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_MAXHP
	public constant integer DAMAGE_STAT_2 = ENUM_STAT_MAXMP
endglobals
//! endtextmacro

//! textmacro buffParam20j0
globals
	public constant integer ID = '20j0'
	public constant string NAME = "늑대의 상"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNSpiritWolf.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real INTERVAL = 0.5
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.225
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_MAGICPOWER
	public constant real DATA_REAL_1 = 0.135
	public constant real DATA_REAL_2 = 0.015
	public constant integer DATA_INTEGER_1 = 60
	public constant integer DATA_INTEGER_2 = 3
endglobals
//! endtextmacro

//! textmacro buffParam20k0
globals
	public constant integer ID = '20k0'
	public constant string NAME = "고대코끼리의 상"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNBlackMammoth.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real INTERVAL = 0.5
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.0175
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_MAXHP
	public constant real DATA_REAL_1 = 0.25
	public constant integer DATA_INTEGER_1 = 20
	public constant integer DATA_INTEGER_2 = 3
endglobals
//! endtextmacro

//! textmacro buffParam20n0
globals
	public constant integer ID = '20n0'
	public constant string NAME = "보강"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAdvStruct.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DATA_REAL_1 = 0.35
	public constant real DATA_REAL_2 = 0.015
endglobals
//! endtextmacro

//! textmacro buffParam20o0
globals
	public constant integer ID = '20o0'
	public constant string NAME = "광란"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNUnholyFrenzy.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.05
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_MAXHP
	public constant real DATA_REAL_1 = 0.6
	public constant real DATA_REAL_2 = 0.05
	public constant real DATA_REAL_3 = 0.1
endglobals
//! endtextmacro

//! textmacro buffParam20p0
globals
	public constant integer ID = '20p0'
	public constant string NAME = "산성 거미줄"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_Web0.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.07
	public constant real DAMAGE_AMPLIFIER_1 = 0.4
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ACCURACY
	public constant real DATA_REAL_1 = 0.33
endglobals
//! endtextmacro

//! textmacro buffParam20s0
globals
	public constant integer ID = '20s0'
	public constant string NAME = "부패가스"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNPlagueCloud.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real DATA_REAL_1 = 0.75
endglobals
//! endtextmacro

//! textmacro buffParam3010
globals
	public constant integer ID = '3010'
	public constant string NAME = "감속"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNSlow.blp"
	public constant integer INDIVISUAL = 1
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
	public constant real DAMAGE_PER_LEVEL = 0.08
	public constant real DAMAGE_AMPLIFIER_1 = 0.02
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_MAGICPOWER
	public constant integer DATA_INTEGER_1 = 15
endglobals
//! endtextmacro

//! textmacro buffParam3030
globals
	public constant integer ID = '3030'
	public constant string NAME = "전격구체"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNOrbOfLightning.blp"
	public constant integer INDIVISUAL = 0
	public constant integer POSITIVE = 1
	public constant boolean DISPLAY = false
	public constant real DATA_REAL_1 = 0.4
	public constant real DATA_REAL_2 = 0.1
	public constant real DATA_REAL_3 = 0.25
endglobals
//! endtextmacro

//! textmacro buffParam3080
globals
	public constant integer ID = '3080'
	public constant string NAME = "순보 v2"
	public constant string ICON_PATH = "ReplaceableTextures\\CommandButtons\\BTNAbility_SavageStrike.blp"
	public constant integer INDIVISUAL = 2
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = false
	public constant integer COUNT = 2
	public constant real DAMAGE_PER_LEVEL = 0.08
	public constant real DAMAGE_AMPLIFIER_1 = 0.25
	public constant real DAMAGE_AMPLIFIER_2 = 0.25
	public constant integer DAMAGE_STAT_1 = ENUM_STAT_ATTACK
	public constant integer DAMAGE_STAT_2 = ENUM_STAT_ACCURACY
	public constant integer DAMAGE_ID_1 = '3081'
endglobals
//! endtextmacro

//! textmacro buffParamg000
globals
	public constant integer ID = 'g000'
	public constant string NAME = "포만감"
	public constant integer INDIVISUAL = 2
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
endglobals
//! endtextmacro

//! textmacro buffParamg001
globals
	public constant integer ID = 'g001'
	public constant string NAME = "포션중독"
	public constant integer INDIVISUAL = 2
	public constant integer POSITIVE = 0
	public constant boolean DISPLAY = true
endglobals
//! endtextmacro

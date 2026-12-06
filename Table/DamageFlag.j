struct DamageFlag extends array
  private static hashtable P_HASH = InitHashtable()
  
  static method getInteger takes integer id, integer index returns integer
    return LoadInteger(P_HASH,id,index)
  endmethod

  static method includeTag takes integer id, integer tag returns boolean
    local integer i = 0
    local integer index
    loop
      exitwhen i >= CONFIG_DAMAGE_TAG_SIZE
      set index = ENUM_DAMAGE_FLAG_TAG_1 + i
      if HaveSavedInteger(P_HASH,id,index) and thistype.getInteger(id,index) == tag then
        return true
      endif
      set i = i + 1
    endloop
    return false
  endmethod

  static method setInteger takes integer id, integer index, integer val returns nothing
    call SaveInteger(P_HASH,id,index,val)
  endmethod

  static method getString takes integer id, integer index returns string
    return LoadStr(P_HASH,id,index)
  endmethod

  static method setString takes integer id, integer index, string val returns nothing
    call SaveStr(P_HASH,id,index,val)
  endmethod

  static method getReal takes integer id, integer index returns real
    return LoadReal(P_HASH,id,index)
  endmethod

  static method setReal takes integer id, integer index, real val returns nothing
    call SaveReal(P_HASH,id,index,val)
  endmethod

  static method getBoolean takes integer id, integer index returns boolean
    return LoadBoolean(P_HASH,id,index)
  endmethod

  static method setBoolean takes integer id, integer index, boolean val returns nothing
    call SaveBoolean(P_HASH,id,index,val)
  endmethod

  // static method setWeaponType takes integer id, integer index, weapontype val returns nothing
  //   call SaveWeaponTypeHandle(P_HASH,id,index,val)
  // endmethod

  // static method getWeaponType takes integer id, integer index returns weapontype
  //   return LoadWeaponTypeHandle(P_HASH,id,index)
  // endmethod

endstruct

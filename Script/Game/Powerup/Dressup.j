library Dressup requires Unit

  struct Dressup extends array

    boolean exists
    integer currentSkin

    private method init takes nothing returns nothing
      set .exists = true
      set .currentSkin = 0
    endmethod

    method change takes integer newSkin returns nothing
      local integer oldSkin = 0
      local Unit caster = Unit(this)
      if .exists != true then
        call init()
      endif
      if .currentSkin == newSkin then
        return
      endif
      if .currentSkin > 0 then
        set oldSkin = .currentSkin
        set .currentSkin = newSkin
        call caster.addSkin(newSkin)
        call caster.removeSkin(oldSkin)
      else
        set .currentSkin = newSkin
        call caster.addSkin(newSkin)
      endif
    endmethod

    method unset takes nothing returns nothing
      if .currentSkin > 0 then
        call Unit(this).removeSkin(.currentSkin)
      endif
      set .exists = false
      set .currentSkin = 0
    endmethod

  endstruct

endlibrary
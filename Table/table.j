library Table

  //! import "Config.j"
  //! import "Enum.j"
  //! import "EnumLookup.j"
  //! import "DamageFlag.j"

  //! import "GeneratedDamageFlag.j"
  //! import "GeneratedBuffParams.j"
  //! import "GeneratedAbilityParams.j"
  //! import "GeneratedAbilityTooltips.j"
  //! import "GeneratedPowerupItems.j"

  struct Table

    private static method onInit takes nothing returns nothing
      call InitDamageFlag()
      call InitEnumLookup()
    endmethod

  endstruct


endlibrary

//! import "UnitData.j"
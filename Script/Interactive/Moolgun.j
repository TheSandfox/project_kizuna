library Moolgun

	struct Moolgun extends Moolgun_prototype

		Effect ef = 0

		static method create takes integer uid, real x, real y, real efscale returns thistype
			local thistype this = allocate(uid,x,y,270.)
			set .ef = Effect.create("Effects\\FacingCircle.mdl",.x,.y,.z,270.)
			call .ef.setColor(255,255,0)
			call .ef.setScale(efscale)
			set .level = 99
			return this
		endmethod

		method onDestroy takes nothing returns nothing
			call .ef.kill()
			set .ef = 0
		endmethod

	endstruct

endlibrary
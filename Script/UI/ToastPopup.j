library ToastPopup

  globals
    constant real P_TIMER_TICK = 0.025
    constant real P_FADEIN = 1.0
    constant real P_SHOW = 4.0
    constant real P_FADEOUT = 1.5

    constant integer P_FLAG_HIDE = -1
    constant integer P_FLAG_FADEIN = 0
    constant integer P_FLAG_SHOW = 1
    constant integer P_FLAG_FADEOUT = 2
  endglobals

  struct ToastPopup extends array

    timer fade_timer
    real timer_progress
    real alpha /* 0.0~1.0 */
    integer flag

    method operator owner takes nothing returns player
      return Player(this)
    endmethod

    method setAlpha takes real v/* 0.0~1.0 */ returns nothing
      if GetLocalPlayer() == .owner then
        call BlzFrameSetAlpha(FRAME_TOAST_POPUP,R2I(254*v))
      endif
    endmethod

    method hide takes nothing returns nothing
      set .flag = P_FLAG_HIDE
      set .timer_progress = 0.
      set .alpha = 0.
      if GetLocalPlayer() == .owner then
        call BlzFrameSetVisible(FRAME_TOAST_POPUP,false)
      endif
      call Timer.pause(.fade_timer)
    endmethod

    static method fadeAction takes nothing returns nothing
      local thistype this = Timer.getData(GetExpiredTimer())
      set .timer_progress = .timer_progress+P_TIMER_TICK
      if .flag == P_FLAG_FADEIN then
        if .timer_progress >= P_FADEIN then
          // 다음단계
          set .timer_progress = .timer_progress - P_FADEIN
          set .flag = P_FLAG_SHOW
          set .alpha = 1.0
        else
          //알파처리
          set .alpha = .timer_progress / P_FADEIN
          call setAlpha(.alpha)
        endif
      elseif .flag == P_FLAG_SHOW then
        if .timer_progress >= P_SHOW then
          // 다음단계
          set .timer_progress = .timer_progress - P_SHOW
          set .flag = P_FLAG_FADEOUT
        else
          // 알파처리
          call setAlpha(1.0)
        endif
      elseif .flag == P_FLAG_FADEOUT then
        if .timer_progress >= P_FADEOUT then
          // 타이머정지
          call hide()
        else
          //알파처리
          set .alpha = 1.0 - (.timer_progress / P_FADEOUT)
          call setAlpha(.alpha)
        endif
      endif
    endmethod

    method startTimer takes nothing returns nothing
      set .timer_progress = 0.
      set .flag = P_FLAG_FADEIN
      call Timer.start(.fade_timer,P_TIMER_TICK,true,function thistype.fadeAction)
    endmethod
    
    method show takes string thumb, string title, string text, sound sndHandle returns nothing
      set .alpha = 0.
      call setAlpha(.alpha)
      if GetLocalPlayer() == .owner then
        call BlzFrameSetVisible(FRAME_TOAST_POPUP,true)
        call BlzFrameSetTexture(FRAME_TOAST_POPUP_THUMB,thumb,0,true)
        call BlzFrameSetText(FRAME_TOAST_POPUP_TITLE,title)
        // call BlzFrameSetText(FRAME_TOAST_POPUP_TEXT,text)
        if sndHandle != null then
          call PlaySoundBJ(sndHandle)
        endif
      endif
      call startTimer()
    endmethod

    static method showAll takes string thumb, string title, string text, sound sndHandle returns nothing
      local integer i = 0
      loop
        exitwhen i >= CONFIG_PLAYER_MAX
        call thistype(i).show(thumb,title,text,sndHandle)
        set i = i + 1
      endloop
    endmethod

    static method create takes player p returns thistype
      local thistype this = GetPlayerId(p)
      set .fade_timer = Timer.new(this)
      call hide()
      return this
    endmethod

    method destroy takes nothing returns nothing
      if .fade_timer != null then
        call Timer.release(.fade_timer)
      endif
    endmethod

  endstruct

endlibrary
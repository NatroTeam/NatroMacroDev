nm_gotoField("Blue Flower")
nm_Move(5000*MoveSpeedFactor, RightKey, FwdKey)
nm_Move(4000*MoveSpeedFactor, FwdKey)
Send "{" RotRight " 2}"
;wait for baby love
DllCall("Sleep","UInt",1000)
if (KingBeetleBabyCheck){
    nm_setStatus("Waiting", "BabyLove Buff")
    nm_Move(2000*MoveSpeedFactor, BackKey)
    DllCall("Sleep","UInt",1500)
    loop 30{
        if (nm_imgSearch("blove.png",25,"buff")[1] = 0){
            break
        }
        DllCall("Sleep","UInt",1000)
    }
    nm_Move(1500*MoveSpeedFactor, FwdKey)
    nm_Move(1500*MoveSpeedFactor, LeftKey)
}
lairConfirmed:=0
nm_Walk(5, RightKey)
Send "{' SC_Space ' down}"
Sleep 200
Send "{' SC_Space ' up}"
nm_Walk(3, RightKey)
nm_Walk(5, RightKey, FwdKey)
nm_gotoRamp()
if (MoveMethod = "walk") {
    nm_gotoramp()
    nm_Walk(67.5, BackKey, LeftKey)
    send '{" RotRight " 4}'
    nm_Walk(23.5, FwdKey)
    nm_Walk(31.5, FwdKey, RightKey)
    nm_Walk(10, RightKey)
    send '{" RotRight " 2}' 
    nm_Walk(28, FwdKey)
    nm_Walk(13, LeftKey)
    nm_Walk(25, RightKey)
    send '{" SC_Space " down}{" FwdKey " down}'
    Walk(12)
    send '{" SC_Space " up}{" FwdKey " up}{" RotLeft " 2}'
    nm_Walk(35, FwdKey)
    nm_Walk(25, RightKey)
    nm_Walk(12, FwdKey)
    nm_Walk(3.5, RightKey)
    send '{" RotRight " 4}'
    nm_Walk(37, Fwdkey)
    nm_Walk(10, FwdKey, LeftKey)
    nm_Walk(5, Backkey)
    nm_Walk(15, RightKey)
    nm_Walk(10, BackKey)
    Sleep(3000) 
    send '{" RotRight " 4}{" RotUp " 3}'
} else {
    nm_gotoramp()
    nm_gotocannon()

    send '{" SC_E " down}'
    sleep 100
    send '{" SC_E " up}'
    HyperSleep(1000)
    send '{" LeftKey " down}'
    HyperSleep(100)
    send '{" SC_space " 2}'
    HyperSleep(900)
    send '{" LeftKey " up}'
    HyperSleep(6000)
    nm_Walk(10, FwdKey, LeftKey)
    nm_Walk(5, Backkey)
    nm_Walk(15, RightKey)
    nm_Walk(10, BackKey)
    Sleep(3000) 
    send '{" RotRight " 4}{" RotUp " 3}'
}
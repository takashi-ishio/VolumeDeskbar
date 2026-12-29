unit Hook;

interface

uses Windows, Messages, DelphiBandForm;

type
    // 構造体やらの定義
    // Delphi 7 では， windows ユニットには定義が存在しないので
    // 自前で定義が必要
    PMouseHookStructEx = ^TMouseHookStructEx;
    tagMOUSEHOOKSTRUCTEX = packed record
      MouseHookStruct: TMouseHookStruct;
      mouseData: DWord;
    end;
    TMouseHookStructEx = tagMOUSEHOOKSTRUCTEX;


    procedure HookMouseWheel(target: TVolumePanel);
    procedure UnhookMouseWheel(target: TVolumePanel);
    function WheelProc(nCode: Integer; wParam: WPARAM;
                                        lParam: LPARAM): LRESULT; stdcall;



implementation

var
    wheelHook: HHOOK;
    targetPanel: TVolumePanel;



function WheelProc(nCode: Integer; wParam: WPARAM; lParam: LPARAM): LRESULT; stdcall;
var
    msg: PMouseHookStructEx;
//    delta: Word;
    window: THandle;
    buf: array [0..127] of char;
begin

    if (nCode >= 0) and (nCode <> HC_NOREMOVE) then begin

        if wParam = WM_MOUSEWHEEL then begin

            msg := PMouseHookStructEx(lParam);
            window := WindowFromPoint(msg.MouseHookStruct.pt);

            GetClassName(window, buf, 127);
            buf[127] := Chr(0);
            if (string(buf) = 'TVolumePanel') then begin
                //delta := HiWord(msg.mouseData);
                PostMessage(GetParent(window), WM_MOUSEWHEEL, msg.mouseData, MakeLParam(1, 1) );
                result := 1;
                exit;
            end;
        end;
    end;
    result := CallNextHookEx(wheelHook, nCode, wParam, lParam);

end;

procedure HookMouseWheel(target: TVolumePanel);
begin
    if wheelHook = 0 then begin
        wheelHook := SetWindowsHookEx(WH_MOUSE, WheelProc, HInstance, 0);
    end;
    targetPanel := target;
end;

procedure UnhookMouseWheel(target: TVolumePanel);
begin
    if (wheelHook <> 0) and (targetPanel = target) then begin
        if UnHookWindowsHookEx(wheelHook) then begin
            wheelHook := 0;
            targetPanel := nil;
        end;
    end;
end;


end.

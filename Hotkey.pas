unit Hotkey;

interface

uses
  Windows, Classes, Menus, ExtCtrls;

    procedure registerAtomForHotkey;
    procedure unregisterAtomForHotkey;

    procedure setHotkey(upKey, downKey, muteKey: TShortcut; targetPanel: TPanel);

    // どの window に対して処理してるかを targetPanel で指定する
    // (別スレッドで新ウィンドウが作られ，情報を上書きされた後は
    //  この呼び出しは何もせずに終了する）
    procedure resetHotkey(targetPanel: TPanel);

var
    upId: Word;
    downId: Word;
    muteId: Word;

implementation

var
    registered: TPanel;
    registeredHandle: THandle;


const
    ATOM_UP = 'VolDeskUP';
    ATOM_DOWN = 'VolDeskDOWN';
    ATOM_MUTE = 'VolDeskMUTE';


procedure registerAtomForHotkey;
begin
    upId := GlobalAddAtom(ATOM_UP);
    downId := GlobalAddAtom(ATOM_DOWN);
    muteId := GlobalAddAtom(ATOM_MUTE);
end;

procedure unregisterAtomForHotkey;
begin
    GlobalDeleteAtom(upId);
    GlobalDeleteAtom(downId);
    GlobalDeleteAtom(muteId);
end;

procedure ShortcutToModifierAndKey(shortcut: TShortcut; var modifier: Cardinal; var Key: Word);
var
    ss: TShiftState;
begin
    ShortCutToKey(shortcut, key, ss);
    modifier := 0;
    if ssShift in ss then modifier := modifier + MOD_SHIFT;
    if ssCtrl in ss then modifier := modifier + MOD_CONTROL;
    if ssAlt in ss then modifier := modifier + MOD_ALT;
end;


procedure setHotkey(upKey, downKey, muteKey: TShortcut; targetPanel: TPanel);
var
    modifier: UINT;
    Key: Word;
begin
    if (registered <> nil) then resetHotkey(registered);

    ShortcutToModifierAndKey(upKey, modifier, key);
    RegisterHotKey(targetPanel.Handle, upId, modifier, Key);

    ShortcutToModifierAndKey(downKey, modifier, key);
    RegisterHotKey(targetPanel.Handle, downId, modifier, Key);

    ShortcutToModifierAndKey(muteKey, modifier, key);
    RegisterHotKey(targetPanel.Handle, muteId, modifier, Key);

    registered := targetPanel;
    registeredHandle := targetPanel.Handle;
end;

procedure resetHotkey(targetPanel: TPanel);
begin
    if registered = nil then exit;
    if targetPanel <> registered then exit;
    registered := nil;

    UnregisterHotKey(targetPanel.Handle, upId);
    UnregisterHotKey(targetPanel.Handle, downId);
    UnregisterHotkey(targetPanel.Handle, muteId);
end;


end.

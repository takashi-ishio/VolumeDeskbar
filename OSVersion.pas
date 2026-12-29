unit OSVersion;

interface

uses
  Windows;

    function isRunningOnVista: boolean;
    function isThemeAvailable: boolean;


implementation

type TDrawThemeParentBackground = function(hwnd: HWND; hdc: HDC; prc: PRECT): HRESULT;


// Return TRUE if Major version is Vista or Later.
function isRunningOnVista: boolean;
var
    osInfo: OSVERSIONINFO;
begin
    osInfo.dwOSVersionInfoSize := sizeof(OSVERSIONINFO);
    if GetVersionEx(osInfo) then begin
        case osinfo.dwPlatformId of
        VER_PLATFORM_WIN32_NT: // NT/2000/XP/Vista
            Result := (osinfo.dwMajorVersion >= 6); // =6) and (osinfo.dwMinorVersion = 0);
        VER_PLATFORM_WIN32_WINDOWS: // Windows 9x/Me
            Result := false;
        else
            Result := false;
        end;
    end else begin
        Result := false;
    end;
end;

// Return whether DrawThemeParentBackground is available or not.
function isThemeAvailable: boolean;
var
    dll: HMODULE;
    procAddr: TDrawThemeParentBackground;
begin
    Result := false;
    dll := LoadLibrary('uxtheme.dll');
    if dll <> 0 then begin
        try
            procAddr := GetProcAddress(dll, 'DrawThemeParentBackground');
            if Assigned(procAddr) then Result := true;
        finally
            FreeLibrary(dll);
        end;
    end;
end;

end.

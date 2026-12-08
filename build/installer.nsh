!macro customInstall
  ; Otorgar permisos completos de lectura y ejecucion (RX) al grupo Users (SID universal S-1-5-32-545)
  nsExec::ExecToLog '"$SYSDIR\icacls.exe" "$INSTDIR" /grant *S-1-5-32-545:(OI)(CI)RX /T /C /Q'

  ; Limpiar instalaciones heredadas por usuario en %LOCALAPPDATA%\Programs\OpenMocap Studio
  ; En instaladores perMachine=true, SetShellVarContext esta en "all"; cambiar temporalmente a "current" y restaurar.
  SetShellVarContext current
  IfFileExists "$LOCALAPPDATA\Programs\OpenMocap Studio\*.*" 0 +2
    RMDir /r "$LOCALAPPDATA\Programs\OpenMocap Studio"
  SetShellVarContext all
!macroend

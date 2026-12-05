@echo off
chcp 65001 >nul
setlocal EnableExtensions

rem ============================================================
rem _corriger_mandelkraft.bat - lanceur du correctif v2.0
rem Prerequis : _corriger_mandelkraft.ps1 a cote de ce fichier,
rem             monolithes deja extraits par _mandelkraft_extractor.ps1
rem Usage    : _corriger_mandelkraft.bat [options du .ps1]
rem            exemple : _corriger_mandelkraft.bat -KitDir "C:\mon dossier\mandelkraft"
rem Codes    : 0 OK, 1 defaut bloquant, 2 prerequis manquant
rem ============================================================

set "SCRIPT=%~dp0_corriger_mandelkraft.ps1"
if not exist "%SCRIPT%" (
	echo [ERREUR] script introuvable : "%SCRIPT%"
	exit /b 2
)

where powershell >nul 2>nul
if errorlevel 1 (
	echo [ERREUR] powershell introuvable dans le PATH
	exit /b 2
)

rem v2.0 : le dossier courant devient celui du script, pour que le KitDir
rem par defaut "mandelkraft" (sortie de l extracteur) soit trouve meme si
rem le lanceur est appele depuis ailleurs.
pushd "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
set "CODE=%ERRORLEVEL%"
popd

echo.
if "%CODE%"=="0" (
	echo [CORRECTIF] termine sans probleme bloquant.
) else (
	echo [CORRECTIF] termine avec le code %CODE% : consulter le journal dans le dossier des monolithes.
)
exit /b %CODE%
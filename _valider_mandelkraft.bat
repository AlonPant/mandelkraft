@echo off
chcp 65001 >nul
setlocal EnableExtensions

rem ============================================================
rem _valider_mandelkraft.bat - lanceur du harnais de validation
rem Prerequis : _install_mandelkraft.ps1 deja execute (projet
rem             installe dans <kit>\mandelkraft).
rem Usage    : _valider_mandelkraft.bat [options du .ps1]
rem            exemple : _valider_mandelkraft.bat -KitDir "C:\mon dossier\mandelkraft"
rem Codes    : 0 aucune erreur, 1 defauts, 2 prerequis manquant
rem ============================================================

set "SCRIPT=%~dp0_valider_mandelkraft.ps1"
if not exist "%SCRIPT%" (
	echo [ERREUR] script introuvable : "%SCRIPT%"
	exit /b 2
)

where powershell >nul 2>nul
if errorlevel 1 (
	echo [ERREUR] powershell introuvable dans le PATH
	exit /b 2
)

rem le dossier courant devient celui du script, pour que le KitDir
rem par defaut et le rapport soient places a cote du kit.
pushd "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
set "CODE=%ERRORLEVEL%"
popd

echo.
if "%CODE%"=="0" (
	echo [VALIDATION] aucune erreur : corpus et projet conformes.
) else (
	echo [VALIDATION] termine avec le code %CODE% : consulter _mandelkraft_validation_rapport.txt.
)
exit /b %CODE%

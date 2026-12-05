@echo off
rem mandelkraft : lanceur manuel du serveur ollama (secours).
rem profil eco adapte a la machine (gtx 960 2 go / i7-4770k / 8 go ram) :
rem une seule requete a la fois, modele garde en memoire 5 minutes.
set OLLAMA_NUM_PARALLEL=1
set OLLAMA_KEEP_ALIVE=5m
set OLLAMA_HOST=127.0.0.1:11434
echo demarrage du serveur ollama (profil eco : 1 requete a la fois, modele garde 5 min)...
where ollama >nul 2>nul
if errorlevel 1 (
  echo [ERREUR] ollama n est pas installe ou n est pas dans le path.
  echo installez ollama puis relancez ce fichier, ou laissez l ide le lancer.
  pause
  exit /b 1
)
ollama serve
pause
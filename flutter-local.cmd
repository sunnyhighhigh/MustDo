@echo off
setlocal
set "PUB_CACHE=%~dp0.pub-cache"
set "FLUTTER_ROOT=%~dp0flutter_user\flutter"
"%~dp0flutter_user\flutter\bin\flutter.bat" %*

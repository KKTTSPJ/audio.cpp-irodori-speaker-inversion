@echo off
rem Makes the Irodori-TTS v4 Large GGUF (not published) from the original checkpoint on Hugging Face.
rem Same as convert_model.bat -Model v4-large. Options: -List, -Type 1  or  -Type q8_0,q4_k, -Yes,
rem -AcceptLicense, -DeleteSource
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\convert_model.ps1" -Model v4-large %*
pause

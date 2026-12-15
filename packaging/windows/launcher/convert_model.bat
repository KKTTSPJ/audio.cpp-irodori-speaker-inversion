@echo off
rem Makes the Irodori-TTS GGUFs that are not published (v5 Small, v5 Small MF, v4 Large) from the
rem original checkpoints on Hugging Face.
rem Options: -List, -Model v5-small / v5-small-mf / v4-large, -Type 1  or  -Type q8_0,q4_k, -Yes,
rem          -AcceptLicense (v4 Large), -DeleteSource
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\convert_model.ps1" %*
pause

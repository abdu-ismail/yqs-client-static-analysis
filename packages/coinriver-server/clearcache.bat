@echo off 
echo 清空IE临时文件目录... 

del /f /s /q "%userprofile%\AppData\Local\Microsoft\Windows\Temporary Internet Files\*.*" 

cls 
echo. 

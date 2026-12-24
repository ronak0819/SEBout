SHELL := cmd.exe

.SILENT:

.PHONY: all restore seboutcore sebout copy-dlls terminal no-terminal clean

all: terminal no-terminal
	@echo ========================================
	@echo [SEBout] All builds succeeded!
	@echo Terminal:    injector\sebout.exe
	@echo No Terminal: injector\sebout_no_terminal.exe
	@echo ========================================

restore:
	@echo [SEBout] Restoring NuGet packages...
	@if not exist SEBoutCore\nuget.exe powershell -Command "Invoke-WebRequest -Uri https://dist.nuget.org/win-x86-commandline/latest/nuget.exe -OutFile SEBoutCore\nuget.exe"
	@SEBoutCore\nuget.exe restore SEBoutCore\SEBoutCore.sln -Verbosity quiet

seboutcore: restore
	@echo [SEBout] Building SEBoutCore.dll (C#)...
	@dotnet build SEBoutCore\SEBoutCore.csproj -c Debug -p:Platform=x64 --nologo -v q

sebout:
	@echo [SEBout] Building sebout.dll (Go)...
	@cd SEBout && go build -o sebout.dll --buildmode=c-shared

copy-dlls: seboutcore sebout
	@echo [SEBout] Copying DLLs to injector directory...
	@if exist SEBoutCore\bin\x64\Debug\SEBoutCore.dll copy /Y SEBoutCore\bin\x64\Debug\SEBoutCore.dll injector\SEBoutCore.dll >nul
	@if exist SEBout\sebout.dll copy /Y SEBout\sebout.dll injector\sebout.dll >nul

terminal: copy-dlls
	@echo [SEBout] Building SEBout (Terminal)...
	@cd injector && go build -o sebout.exe

no-terminal: copy-dlls
	@echo [SEBout] Building SEBout (No Terminal)...
	@cd injector && go build -ldflags="-H windowsgui" -o sebout_no_terminal.exe

clean:
	@echo [SEBout] Cleaning artifacts...
	@if exist SEBoutCore\bin rmdir /S /Q SEBoutCore\bin
	@if exist SEBoutCore\obj rmdir /S /Q SEBoutCore\obj
	@if exist SEBoutCore\packages rmdir /S /Q SEBoutCore\packages
	@if exist SEBoutCore\nuget.exe del /F /Q SEBoutCore\nuget.exe
	@if exist SEBout\sebout.dll del /F /Q SEBout\sebout.dll
	@if exist SEBout\sebout.h del /F /Q SEBout\sebout.h
	@if exist injector\SEBoutCore.dll del /F /Q injector\SEBoutCore.dll
	@if exist injector\sebout.dll del /F /Q injector\sebout.dll
	@if exist injector\sebout.exe del /F /Q injector\sebout.exe
	@if exist injector\sebout_no_terminal.exe del /F /Q injector\sebout_no_terminal.exe
	@echo [SEBout] Clean complete.

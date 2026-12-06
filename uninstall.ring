# Removes what setup.ring extracted : the loader and the folders of the package

func main
	? "Removing the Report Designer package"
	cDir = CurrentDir()
	chdir(exefolder() + "../")
	remove("bin/load/reportlib.ring")
	OSDeleteFolder("libraries/reportlib")
	OSDeleteFolder("samples/UsingReportLib")
	OSDeleteFolder("tools/reportdesigner")
	chdir(cDir)

func OSDeleteFolder cFolder
	if isWindows()
		system("rd /s /q " + substr(cFolder, "/", "\") + " >nul 2>nul")
	else
		system("rm -r " + cFolder + " > /dev/null")
	ok

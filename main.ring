# ringpm run reportdesigner : starts the designer (installed in ring/tools/reportdesigner)

func main
	? "Report Designer : starting the designer"
	? "The library : load " + char(34) + "reportlib.ring" + char(34) + "   The samples : ring/samples/UsingReportLib"
	cDir = CurrentDir()
	chdir(exefolder() + "../tools/reportdesigner")
	system('"' + exefilename() + '" reportdesigner.ring')
	chdir(cDir)

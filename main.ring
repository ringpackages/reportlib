# ringpm run reportlib : starts the designer (installed in ring/tools/reportdesigner)

func main
	? "Report Designer : starting the designer"
	? "The samples : ring/samples/UsingReportLib"
	cDir = CurrentDir()
	chdir(exefolder() + "../tools/reportdesigner")
	system('"' + exefilename() + '" reportdesigner.ring')
	chdir(cDir)

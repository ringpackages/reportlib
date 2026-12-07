# ringpm run reportlib : starts the designer (installed in ring/tools/reportdesigner)

func main
	? "ReportLib (A Report Engine and a Visual Report Designer"
	? "The samples : ring/samples/UsingReportLib"
	? "Starting the designer"
	cDir = CurrentDir()
	chdir(exefolder() + "../tools/reportdesigner")
	system('"' + exefilename() + '" reportdesigner.ring')
	chdir(cDir)

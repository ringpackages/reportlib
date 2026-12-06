# Installing the package = extracting one zip file into the Ring folder (faster than copying hundreds of files)
#	tools/reportdesigner/		the library, the designer, the samples, the tests and the documentation
#	bin/load/reportlib.ring		so that  load "reportlib.ring"  works in every program
load "stdlibcore.ring"
load "ziplib.ring"

func main
	? "Extracting File : reportdesigner.zip"
	cDir = CurrentDir()
	chdir(exefolder() + "../extensions")
	zip_extract_allfiles("reportdesigner.zip", "..")
	remove("reportdesigner.zip")
	chdir(cDir)
